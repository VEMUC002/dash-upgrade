# Upgrade results

Each row is one run of `eval/run_eval.sh` against `fixture/app`. `pass` means pub get, analyze, and test succeeded on the source at that step. The internal column is `skipped` because no private-host credentials were present. A row does not mean every line in `checks.md` was exercised.

These rows are one sequential upgrade on 2026-12-15, from 3.35.3 up to 3.50.2. 3.50.2 is the current pin.

| Date | Flutter | Kind | pub.dev | Internal host | Analyze | Test | Result | Note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-15 | 3.50.2 | sdk | pass | skipped | pass | pass | pass | Current pin. Sequential step onto `package:material_ui/material_ui.dart`. That package requires Flutter `>=3.47.0` and Dart `^3.13.0`. |
| 2026-12-15 | 3.44.2 | sdk | pass | skipped | pass | pass | pass | Sequential step. Passed on the source at this step. |
| 2026-12-15 | 3.41.6 | sdk | pass | skipped | pass | pass | pass | Sequential step. Passed on the source at this step. |
| 2026-12-15 | 3.38.2 | sdk | pass | skipped | pass | pass | pass | Sequential step. Passed on the source at this step. |
| 2026-12-15 | 3.35.3 | sdk | pass | skipped | pass | pass | pass | Sequential step. Where this upgrade started. |

Versions not listed have not been run.
