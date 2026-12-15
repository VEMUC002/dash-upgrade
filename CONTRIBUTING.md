# Contributing

Changes to Dash land through a pull request. `main` does not accept direct pushes.

## Open a pull request

1. Fork [VEMUC002/dash-upgrade](https://github.com/VEMUC002/dash-upgrade).
2. Create a branch from `main`.
3. Make the change. If you change the skill, say which Flutter versions you ran and what passed or failed.
4. Push the branch to your fork.
5. Open a pull request against `main`. Fill in the template.

The pinned Flutter 3.50.2 check must pass before the pull request can merge. The stable-channel job records the newest stable and is allowed to fail when that SDK is newer than the pin.

## What belongs here

- Fixes to the skill, the checklist, or the release-order rules.
- Fixture changes that keep `eval/run_eval.sh` honest.
- A recorded eval row when you actually ran a Flutter version.

## What does not belong here

- Tokens, keystores, or `pub-tokens.json`.
- A private package host URL that is not the `pub.example.invalid` placeholder.
- A direct commit on `main`.

## Maintainer merge

Review the diff, wait for the pinned check, then squash-merge. Delete the branch after merge.
