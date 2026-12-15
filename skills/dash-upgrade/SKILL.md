---
name: dash-upgrade
description: >
  Upgrades a Flutter app or package past a patch release, including minor and
  major Flutter versions. Named for Dash, the Flutter mascot. Detects the
  newest stable SDK, bumps FVM and CI pins, fixes breaking changes, chooses
  package semver, and orders draft releases so pub get can solve. Use when the
  user asks to upgrade Flutter, run Dash, move to the latest stable, bump the
  Flutter pin, or take a minor or major Flutter update.
---

# Dash upgrade

Upgrade any Flutter version change above a patch. A patch (`3.44.0` → `3.44.2`) is a pin update only. A minor (`3.44` → `3.50`) or a major (`3` → `4`) gets the full program: read the breaks, fix them, and sequence package releases. Flutter ships breaking changes inside minor releases. Do not treat "minor" as safe.

Follow the target repo's `.cursor/rules`. Those rules override this skill. Do not commit, push, merge, or open a PR unless that message asked for it. Merging a package to its release branch often publishes it. Never publish.

## Terms

| Word | Meaning |
| --- | --- |
| Wish list | `pubspec.yaml` ranges |
| Shelf | The package host (pub.dev or a private host) |
| Receipt | `pubspec.lock`, one exact version plus checksum |
| Solve | `pub get` choosing versions that satisfy every wish list |

Publishing puts source on the shelf. It does not edit any app's receipt. A library's own lock is not published. The app switches versions only when its receipt is written again.

`^2.4.0` means `>=2.4.0 <3.0.0`. `>=2.0.0 <4.0.0` allows 2 and 3. Narrowing so an old solve no longer works is a breaking change of the package you are editing. Dev dependencies are not installed by dependents, but they must already be on the shelf or the publisher's own `pub get` fails.

Read [reference.md](reference.md) for semver and order. Complete every row in [checks.md](checks.md).

## Steps

```
- [ ] 0. Ask, then read the official fix
- [ ] 1. Classify the SDK delta
- [ ] 2. Read breaking changes in the skipped range
- [ ] 3. Inventory pins and internal packages
- [ ] 4. Move the pin and solve
- [ ] 5. Fix breaks
- [ ] 6. Choose semver and release order
- [ ] 7. Complete checks.md
- [ ] 8. Hand back draft branches, not a publish
```

### 0. Ask, then read the official fix

Ask before editing when the answer changes the result and this message did not already answer it:

- Which SDK, if they did not name one: newest stable, or a version they name.
- Whether older SDKs must still compile. Some official migrations cannot.
- Which repos are in scope.
- Whether to open draft PRs.

Do not ask again for a fact they already gave. Do not start the edit while a required answer is missing.

Then read, in this order, and follow the first source that says how to change the code:

1. The analyzer message, the Flutter breaking-change page, and the SDK changelog for that version. Primary pages are `docs.flutter.dev`, the Flutter changelog, and `github.com/flutter/flutter`.
2. The package README, changelog, and example on pub.dev for the package named in that message.
3. A migration guide linked from those pages.
4. A secondary article, including Medium, only when the official page does not show the code change. Name the URL in the report. If it disagrees with the official page, follow the official page.

Use the replacement the source names. Do not add an ignore comment, a compatibility wrapper, or a copy of framework code when the documented fix is an import, a `dart fix`, or a dependency.

### 1. Classify the SDK delta

Find the current pin in `.fvmrc`, `.fvm/fvm_config.json`, workflow `flutter-version` / `flutter_version` keys, Dockerfiles, asdf/mise files, and `environment:` SDK bounds.

Find the newest stable, not beta. Prefer `fvm releases`. Otherwise read the stable entry in the Flutter releases JSON.

| Delta | What to do |
| --- | --- |
| No newer stable | Stop and say the pin is current. |
| Patch only | Update the pin, `pub get`, analyze, and complete the patch sections of checks.md. |
| Minor or major | Full program below. |

### 2. Read breaking changes

Read the Flutter breaking-change notes for every version after the current pin through the target. List each one this repo can hit. Apply the official `dart fix` / migration the note names. Then fix what the fixer leaves.

### 3. Inventory

From the repo and sibling checkouts the user pointed at, list apps, libraries that will be published, Flutter pins, Dart SDK bounds, and hosted dependencies split into library dependencies and dev/example dependencies.

A dev or example dependency on a version that is not on the shelf yet blocks that package's CI. A library dependency on an unpublished version blocks CI and every consumer.

### 4. Move the pin and solve

Install the SDK with FVM when the repo uses FVM. Write the same version into every pin from step 1.

Run `pub get` on the new SDK. Do not run `pub upgrade` unless a locked version is outside the new wish list.

If the solve fails, read the first constraint that rejected the SDK or a package and fix that wish list or the code. Do not delete the lock and commit a surprise upgrade of unrelated packages.

### 5. Fix breaks

Work the breaks. Do not stop at the first analyzer error.

- Run the repo analyzer and fix what it reports.
- Change imports and types the SDK removed or renamed.
- If a library still compiles on the previous Flutter and the new one, widen its SDK bound.
- If callers must change, or the range drops a major callers still use, bump that library's major.
- Do not add tests unless the user asked. Run existing tests only when the repo's rules allow it.

### 6. Semver and order

Follow [reference.md](reference.md).

1. Packages that only widen a range, and still solve against the shelf today, can be released first.
2. A package whose CI needs a new dev or example dependency waits until that dependency is on the shelf.
3. The library with the breaking API waits until the versions its CI needs are on the shelf.
4. The app is last. Its finished receipt names hosted versions. A path override is a local check, not the finished receipt.

One local branch per package. Open draft PRs only when the user asked in that message. Never merge.

### 7. Complete the checklist

Mark every applicable row in [checks.md](checks.md). Fix failures. The upgrade is unfinished while any row is unmarked or failed.

On a patch, complete only Pin and toolchain, Pub solve, Analyzer, and CI and security.

### 8. Report

```markdown
## Flutter <old> → <new> (<patch|minor|major>)

## Breaking changes that applied
- <note>: <file or package changed>

## Release order
1. <package> <version> — <why this slot>

## Checks
- pass: <n>
- n/a: <n>
- fail: <n>

## App receipt
<solved on hosted versions | waiting on these publishes>

## Not done
- <tests skipped, PRs not opened, merges not done>
```

## Fixture

This repo's `fixture/app` is the weather app the eval runs. It calls the Open-Meteo HTTP API, keeps saved cities in a sembast database, injects those services with get_it, searches with a BLoC, and loads the forecast with Riverpod. `http`, `flutter_bloc`, `flutter_riverpod`, `get_it`, and `sembast` come from pub.dev. `pubspec.internal.yaml` adds one private hosted package. Public CI solves the pub.dev app. The private fetch runs only when the host, token, package name, and constraint are present. Record the result with `eval/run_eval.sh`.

## Hard stops

- Do not merge, tag, or publish.
- Do not bump a package major only because Flutter's minor number changed.
- Do not widen every dependency to latest while fixing the SDK.
- Do not commit a lock that points at `path:` for a package the app normally takes from the host, unless the user asked for that override.
- Do not put tokens, keystores, or `pub-tokens.json` in the diff.
