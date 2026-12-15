# dash-upgrade

Dash upgrades a Flutter app or library to a newer stable SDK. A patch only moves the pin. A minor or major release reads the breaking changes, fixes them, and orders package releases so `pub get` can solve. Dash does not merge and does not publish.

License: [MIT](LICENSE). Changes go through a pull request. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Usage

Install the skill once:

```bash
git clone https://github.com/VEMUC002/dash-upgrade.git
ln -s "$(pwd)/dash-upgrade/skills/dash-upgrade" ~/.cursor/skills/dash-upgrade
```

Open the Flutter project you want to upgrade, not this repository. In Cursor, ask for the upgrade in plain language:

```text
Upgrade this project to the latest stable Flutter.
```

```text
Run Dash on this app. Target Flutter 3.50.2. Older SDKs do not need to keep compiling. Do not open a pull request.
```

Name the SDK if you do not want the newest stable. Say whether older SDKs must still compile, which repos are included, and whether Dash should open draft pull requests. If you leave any of those out, Dash asks before it edits.

Dash then reads the Flutter changelog and the package page for whatever the analyzer names, applies that fix, and reports:

- the old and new Flutter versions
- each breaking change it applied, and the file
- the package release order
- whether the app's `pubspec.lock` is solved, or which publishes it is waiting on

It will not merge a package, and it will not publish one. You review the diff and publish yourself.

## Results

`eval/run_eval.sh` solves the [pub.dev](https://pub.dev/) packages in `fixture/app`, analyzes, and tests. Newest first. A version that is not listed has not been run. The log is [results/upgrades.md](results/upgrades.md).

| Date | Flutter | pub.dev | Internal host | Analyze | Test | Result | Note |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-15 | 3.50.2 | pass | skipped | pass | pass | pass | Pin. Imports `package:material_ui/material_ui.dart`, which requires Flutter `>=3.47.0`. |
| 2026-12-15 | 3.44.2 | fail | skipped | not run | not run | fail | Dart 3.12.2. The fixture now requires Dart `^3.13.0`. |
| 2026-12-15 | 3.41.6 | fail | skipped | not run | not run | fail | Dart 3.11.4. Same SDK bound. |
| 2026-12-15 | 3.38.2 | fail | skipped | not run | not run | fail | Dart 3.10.0. Same SDK bound. |
| 2026-12-15 | 3.35.3 | fail | skipped | not run | not run | fail | Dart 3.9.2. Same SDK bound. |

The internal column stays `skipped` until a private host is configured. The fixture's private dependency is a placeholder and is not fetched in public CI.
