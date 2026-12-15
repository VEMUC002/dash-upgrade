# Upgrade results

Each row is one run of `eval/run_eval.sh` against `fixture/app` on that Flutter SDK. `pass` means pub get, analyze, and test succeeded. The internal column is `skipped` because no private-host credentials were present. A row does not mean every line in `checks.md` was exercised.

| Date | Flutter | Kind | pub.dev | Internal host | Analyze | Test | Result | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-15 | 3.50.2 | sdk | pass | skipped | pass | pass | pass | Pin. Imports `package:material_ui/material_ui.dart`. That package requires Flutter `>=3.47.0` and Dart `^3.13.0`. |
| 2026-12-15 | 3.44.2 | sdk | fail | skipped | not run | not run | fail | Dart 3.12.2 is outside `sdk: ^3.13.0`. |
| 2026-12-15 | 3.41.6 | sdk | fail | skipped | not run | not run | fail | Dart 3.11.4 is outside `sdk: ^3.13.0`. |
| 2026-12-15 | 3.38.2 | sdk | fail | skipped | not run | not run | fail | Dart 3.10.0 is outside `sdk: ^3.13.0`. |
| 2026-12-15 | 3.35.3 | sdk | fail | skipped | not run | not run | fail | Dart 3.9.2 is outside `sdk: ^3.13.0`. |

Versions not listed have not been run.
