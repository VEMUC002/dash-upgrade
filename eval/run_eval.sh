#!/usr/bin/env bash
# Mechanical gate for fixture/app. Does not replace checks.md.
# Never prints INTERNAL_PUB_TOKEN.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/fixture/app"
RESULTS="$ROOT/results/upgrades.md"
KIND="local"
RECORD=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --kind) KIND="$2"; shift 2 ;;
    --record) RECORD=1; shift ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [[ ! -f "$APP/pubspec.yaml" || ! -f "$APP/pubspec.internal.yaml" ]]; then
  echo "Fixture pubspecs are missing." >&2
  exit 1
fi

if grep -E -n 'ghp_|github_pat_|BEGIN (RSA |OPENSSH )?PRIVATE KEY|pub-tokens\.json' \
  "$APP/pubspec.yaml" "$APP/pubspec.internal.yaml" >/dev/null; then
  echo "A fixture pubspec contains secret-shaped text." >&2
  exit 1
fi

if grep -n 'pub.example.invalid' "$APP/pubspec.yaml" >/dev/null; then
  echo "The public pubspec must not name the private host." >&2
  exit 1
fi

if ! grep -n 'hosted:' "$APP/pubspec.internal.yaml" >/dev/null \
  || ! grep -n 'pub.example.invalid' "$APP/pubspec.internal.yaml" >/dev/null; then
  echo "pubspec.internal.yaml must declare a private hosted dependency." >&2
  exit 1
fi

for name in http flutter_bloc flutter_riverpod get_it sembast material_ui; do
  if ! grep -n "^  ${name}:" "$APP/pubspec.yaml" >/dev/null; then
    echo "Public pubspec is missing pub.dev dependency: $name" >&2
    exit 1
  fi
done

flutter_cmd() {
  if [[ -f .fvmrc || -f "$APP/.fvmrc" ]] && command -v fvm >/dev/null 2>&1; then
    fvm flutter "$@"
  else
    flutter "$@"
  fi
}

PUB_DEV="fail"
INTERNAL="skipped"
ANALYZE="fail"
TEST="fail"
RESULT="fail"

pushd "$APP" >/dev/null
VERSION="$(flutter_cmd --version | awk 'NR==1 { print $2 }')"
if [[ -z "$VERSION" ]]; then
  echo "Could not read the Flutter version." >&2
  exit 1
fi
if flutter_cmd pub get; then
  PUB_DEV="pass"
fi
if [[ "$PUB_DEV" == "pass" ]] && flutter_cmd analyze; then
  ANALYZE="pass"
fi
if [[ "$ANALYZE" == "pass" ]] && flutter_cmd test; then
  TEST="pass"
fi
popd >/dev/null

if [[ -n "${INTERNAL_PUB_HOST:-}" && -n "${INTERNAL_PUB_TOKEN:-}" \
  && -n "${INTERNAL_PACKAGE_NAME:-}" && -n "${INTERNAL_PACKAGE_CONSTRAINT:-}" ]]; then
  INTERNAL="fail"
  if [[ "$INTERNAL_PUB_HOST" != https://* ]]; then
    echo "INTERNAL_PUB_HOST must be an https URL." >&2
  elif [[ ! "$INTERNAL_PACKAGE_NAME" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
    echo "INTERNAL_PACKAGE_NAME is not a Dart package name." >&2
  elif [[ "$INTERNAL_PACKAGE_CONSTRAINT" == *$'\n'* ]]; then
    echo "INTERNAL_PACKAGE_CONSTRAINT must be one line." >&2
  else
    TMP="$(mktemp -d)"
    mkdir -p "$TMP/app"
    cp "$APP/.fvmrc" "$TMP/app/.fvmrc"
    python3 - "$APP/pubspec.yaml" "$TMP/app/pubspec.yaml" <<'PY'
import os, sys
src, dest = sys.argv[1], sys.argv[2]
text = open(src).read()
block = (
    "  {name}:\n"
    "    hosted:\n"
    "      name: {name}\n"
    "      url: {url}\n"
    "    version: {constraint}\n"
).format(
    name=os.environ["INTERNAL_PACKAGE_NAME"],
    url=os.environ["INTERNAL_PUB_HOST"],
    constraint=os.environ["INTERNAL_PACKAGE_CONSTRAINT"],
)
needle = "dev_dependencies:\n"
if needle not in text:
    raise SystemExit("public pubspec has no dev_dependencies block")
open(dest, "w").write(text.replace(needle, block + needle, 1))
PY
    if (
      cd "$TMP/app"
      flutter_cmd pub token add "$INTERNAL_PUB_HOST" --env-var INTERNAL_PUB_TOKEN
      flutter_cmd pub get
    ); then
      INTERNAL="pass"
    fi
    rm -rf "$TMP"
  fi
fi

if [[ "$PUB_DEV" == "pass" && "$ANALYZE" == "pass" && "$TEST" == "pass" \
  && "$INTERNAL" != "fail" ]]; then
  RESULT="pass"
fi

echo "Flutter $VERSION kind=$KIND pub.dev=$PUB_DEV internal=$INTERNAL analyze=$ANALYZE test=$TEST result=$RESULT"

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  {
    echo "### Fixture eval"
    echo ""
    echo "| Flutter | Kind | pub.dev | Internal host | Analyze | Test | Result |"
    echo "| --- | --- | --- | --- | --- | --- | --- |"
    echo "| $VERSION | $KIND | $PUB_DEV | $INTERNAL | $ANALYZE | $TEST | $RESULT |"
  } >> "$GITHUB_STEP_SUMMARY"
fi

if [[ "$RECORD" -eq 1 ]]; then
  mkdir -p "$(dirname "$RESULTS")"
  if [[ ! -f "$RESULTS" ]]; then
    cat > "$RESULTS" <<'EOF'
# Upgrade results

Each row is one run of `eval/run_eval.sh` against `fixture/app`. `pass` means pub get, analyze, and test succeeded. The internal column is `skipped` when no private-host credentials were present, and `pass` only when a private `pub get` succeeded. A row does not mean every line in `checks.md` was exercised.

| Date | Flutter | Kind | pub.dev | Internal host | Analyze | Test | Result |
| --- | --- | --- | --- | --- | --- | --- | --- |
EOF
  fi
  DATE="$(date -u +%Y-%m-%d)"
  echo "| $DATE | $VERSION | $KIND | $PUB_DEV | $INTERNAL | $ANALYZE | $TEST | $RESULT |" >> "$RESULTS"
fi

if [[ "$RESULT" != "pass" ]]; then
  exit 1
fi
