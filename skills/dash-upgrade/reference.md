# Solve, semver, and release order

Read this when step 6 needs a version number or an order. The checklist is [checks.md](checks.md). Step 0 of the skill decides which source to follow before any edit.

## Where a fix comes from

1. Analyzer text, Flutter breaking-change page, SDK changelog.
2. The named package's README, changelog, and example on pub.dev.
3. A migration guide linked from those.
4. A secondary article only when those pages do not show the code change. Record the URL. The official page wins if they disagree.

`material_ui` is the documented replacement for `package:flutter/material.dart` after Flutter 3.47. Its pubspec requires Flutter `>=3.47.0` and Dart `^3.13.0`. An app that takes that dependency no longer solves on older SDKs. That is the break, not a reason to ignore the deprecation.

## Who picks the version

The wish list (`pubspec.yaml`) records a range. The shelf stores every published version. `pub get` writes one exact version into the consumer's receipt (`pubspec.lock`).

A library published before the new major of its dependency still resolves to the previous major when that is the newest version the range allows and the new major is not on the shelf yet. After the new major is published, an existing receipt stays until `pub upgrade` or a fresh solve. The app's receipt is the switch.

`^1.2.3` after 1.0.0 means `>=1.2.3 <2.0.0`. `^0.2.3` means `>=0.2.3 <0.3.0`. A stable constraint does not select a prerelease.

## What is breaking

Bump the major when any of these is true:

- A public name, type, or signature changed.
- A type exported from this package comes from a dependency, and that dependency moved a major.
- The lowest Dart or Flutter SDK this package allows was raised, and older SDKs can no longer solve.
- A dependency range was narrowed so an app that solved before no longer solves. Moving `ui_kit: '>=2.0.0 <4.0.0'` to `^3.0.0` drops every app still on ui_kit 2.

Before 1.0.0, that break is a minor bump (`0.2.0` → `0.3.0`).

Widen instead of narrowing when the same source compiles on both sides. A widen is a minor or a patch.

## Dependency kinds

| Kind | Installed for dependents? | Blocks |
| --- | --- | --- |
| Library dependency | Yes | This package's CI and every consumer solve |
| Dev or example dependency | No | This package's own `pub get` and CI only |
| `dependency_overrides` / path | Root package only | Nothing for consumers. `pub publish` rejects a path dependency |

The author's lock is not uploaded.

## Order

1. A package that still solves against versions already on the shelf, and whose public API still works for current callers, goes first.
2. A package that depends, including through dev or example, on a version not yet on the shelf waits until that version is published.
3. Repeat until every library has a slot.
4. The application is last. Write its receipt after the hosted versions it should name are on the shelf.

Two packages with no edge between them can share a slot.

## Worked example

`icons` 4.2.0 allows `ui_kit >=2.0.0 <4.0.0` and still compiles on ui_kit 2. `ui_kit` 3.0.0 changes `ThemeData` and its example depends on `icons: ^4.2.0`. The app depends on both.

1. Publish `icons` 4.2.0. Current apps stay on ui_kit 2 until their own receipt is rewritten.
2. Publish `ui_kit` 3.0.0. Its CI can now fetch `icons` 4.2.0.
3. Change the app wish list if it still says `ui_kit: ^2.0.0`. Regenerate the app receipt.

If `icons` had been narrowed to `ui_kit: ^3.0.0`, `icons` would need a major and could not go out before ui_kit 3.

## Pins

Write the target Flutter version everywhere the repo already names it: `.fvmrc`, `.fvm/fvm_config.json`, workflow `flutter-version` / `flutter_version`, Docker and devcontainer images, asdf/mise pins, and `environment.sdk` / `environment.flutter` when the new SDK falls outside the old bound. Update a README badge only when it states a version a human would follow.

Do not invent a new pin file. Do not leave CI on the old SDK after the local pin moved.
