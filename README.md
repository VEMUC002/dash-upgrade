# dash-upgrade

An agent skill for moving a Flutter app or library to a newer stable SDK. The name is Dash, Flutter's mascot. A patch release only moves the pin. A minor or major release reads the breaking changes, fixes them, and orders package releases so `pub get` can solve. The skill does not merge or publish. Merging a package to its release branch is what puts it on the package host.

The skill files are in [`skills/dash-upgrade`](skills/dash-upgrade/SKILL.md). Open this repo in Cursor, or symlink that directory to `~/.cursor/skills/dash-upgrade`.

License: [MIT](LICENSE). Changes go through a pull request. See [CONTRIBUTING.md](CONTRIBUTING.md). `main` does not accept direct pushes.

## What has passed

The mechanical gate is `eval/run_eval.sh`. It solves [pub.dev](https://pub.dev/) packages, analyzes, and tests `fixture/app`. It does not walk every line of [checks.md](skills/dash-upgrade/checks.md). That checklist is what the agent completes during a real upgrade.

The same weather-app source was solved on each SDK below. Newest first.

| Date | Flutter | pub.dev | Internal host | Analyze | Test | Result | Note |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-15 | 3.50.2 | pass | skipped | pass | pass | pass | Pin. Imports `package:material_ui/material_ui.dart`, which requires Flutter `>=3.47.0`. |
| 2026-12-15 | 3.44.2 | fail | skipped | not run | not run | fail | Dart 3.12.2. The fixture now requires Dart `^3.13.0`. |
| 2026-12-15 | 3.41.6 | fail | skipped | not run | not run | fail | Dart 3.11.4. Same SDK bound. |
| 2026-12-15 | 3.38.2 | fail | skipped | not run | not run | fail | Dart 3.10.0. Same SDK bound. |
| 2026-12-15 | 3.35.3 | fail | skipped | not run | not run | fail | Dart 3.9.2. Same SDK bound. |

A Flutter version that is not in this table has not been run. The log is [results/upgrades.md](results/upgrades.md).

The internal column is `skipped` until a private host is configured. `pubspec.internal.yaml` declares that dependency at `https://pub.example.invalid` so the public app never fetches it. A real private `pub get` runs only when `INTERNAL_PUB_HOST`, `INTERNAL_PUB_TOKEN`, `INTERNAL_PACKAGE_NAME`, and `INTERNAL_PACKAGE_CONSTRAINT` are set.

## Free cloud, and what stays private

Yes, the public half runs on GitHub-hosted runners, which are free for a public repository. The workflow in `.github/workflows/eval.yml` asks for `contents: read` only. It does not publish, and it does not write back to the repo.

Two jobs run on every push and pull request:

- `pub.dev fixture` uses the current stable channel.
- `pinned 3.50.2` uses the SDK named in `fixture/app/.fvmrc`.

The private-host job does not run on pull requests. It runs only when someone with access to this repo starts **eval** by hand and checks **internal**. The token is a repository secret named `INTERNAL_PUB_TOKEN`. The host, package name, and version constraint are the secrets `INTERNAL_PUB_HOST`, `INTERNAL_PACKAGE_NAME`, and `INTERNAL_PACKAGE_CONSTRAINT`. Fork pull requests never receive those secrets. The runner is destroyed when the job ends. The token is passed to `dart pub token` through an environment variable and is not written into the fixture.

Do not put a real token, a keystore, or `pub-tokens.json` in this repo. The placeholder host in `pubspec.internal.yaml` is not a credential.

This does not use a paid agent cloud. GitHub Actions only checks that the fixture still builds. Asking the skill to upgrade an application is a local agent session in the target repo.

## Install and publish

This repository is the publishable plugin. [`.cursor-plugin/plugin.json`](.cursor-plugin/plugin.json) is the Cursor plugin manifest, and `skills/dash-upgrade` is the skill.

Install it for every project on your machine:

```bash
ln -s /path/to/dash-upgrade/skills/dash-upgrade ~/.cursor/skills/dash-upgrade
```

To publish it for other people, this repo is public under [VEMUC002/dash-upgrade](https://github.com/VEMUC002/dash-upgrade). In Cursor, add the plugin from that GitHub repository. Marketplace review, if you submit it there, is a separate Cursor account step. This push does not submit it to the marketplace.

## Fixture

`fixture/app` is a weather screen. Search goes through a BLoC. The selected city's forecast goes through Riverpod. `get_it` injects the HTTP client and the database. The HTTP client calls the Open-Meteo geocoding and forecast APIs. Saved cities are stored with sembast. Those packages are from pub.dev. The private dependency is only in `pubspec.internal.yaml`. Tests use a fake API and an in-memory database, so CI does not call the network.

```bash
cd fixture/app
fvm flutter test
```

From the repo root, the recorded gate is:

```bash
./eval/run_eval.sh --kind local --record
```

## Secrets for a private package

In the GitHub repo settings, add:

| Secret | Example shape |
| --- | --- |
| `INTERNAL_PUB_HOST` | `https://your-private-pub.example` |
| `INTERNAL_PUB_TOKEN` | the host's publish or read token |
| `INTERNAL_PACKAGE_NAME` | `internal_kit` |
| `INTERNAL_PACKAGE_CONSTRAINT` | `^1.2.0` |

Then run the **eval** workflow manually with **internal** checked. That run is the first time the internal column can be `pass`.
