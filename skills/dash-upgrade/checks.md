# Upgrade checks

Walk every row. Mark it `pass` or `n/a`. `n/a` needs the reason this repo cannot hit that item. A `fail` is unfinished work, not a final mark. A minor or major Flutter move is done only when every row is `pass` or `n/a`.

A patch move (`3.44.0` → `3.44.2`) completes the Pin, Solve, Analyzer, and Secrets sections only.

## Pin and toolchain

- [ ] Current pin recorded before any edit (file and version)
- [ ] Target is stable, not beta or master
- [ ] Delta classified: patch, minor, or major
- [ ] `.fvmrc` matches the target, or n/a if the repo does not use FVM
- [ ] `.fvm/fvm_config.json` and `.fvm/release` match, or n/a
- [ ] `.vscode/settings.json` FVM path still points at the chosen SDK
- [ ] asdf `.tool-versions`, mise `mise.toml`, or Volta-style pin updated, or n/a
- [ ] Every workflow key `flutter-version` and `flutter_version` matches
- [ ] Codemagic, Bitrise, Cirrus, and GitLab CI images match, or n/a
- [ ] Dockerfile and devcontainer Flutter image match, or n/a
- [ ] Melos `sdkPath` / scripts that call a hardcoded `flutter` binary match, or n/a
- [ ] README badge or stated SDK version matches, when one exists
- [ ] Renovate or Dependabot Flutter rule still matches the new pin, or n/a
- [ ] `environment.sdk` allows the Dart version shipped with this Flutter
- [ ] `environment.flutter` allows this Flutter, when the key exists
- [ ] No leftover pin still names the old SDK

## Breaking-change notes

- [ ] Release notes and breaking-change page read for every version after the old pin, up to and including the target
- [ ] Each note marked applies or does not apply, with the file that proves it
- [ ] Official `dart fix` / migration from those notes has been run
- [ ] Fixes the migrator skipped are done in code
- [ ] Deprecated API use that the new SDK treats as an error is gone
- [ ] Infos the repo treats as fatal are gone

## Dart and Flutter API

- [ ] `dart:html`, `dart:js`, and `dart:js_util` migrated to `package:web` and `dart:js_interop` where the SDK removed the old libraries
- [ ] `window` singleton uses `View.of` / `PlatformDispatcher` where required
- [ ] `textScaleFactor` uses `TextScaler` where required
- [ ] `WillPopScope` uses `PopScope` where required
- [ ] `MaterialState` uses `WidgetState` where required
- [ ] `Color.withOpacity` / `Color.value` uses the replacement the notes name
- [ ] `ThemeData` constructors and `ColorScheme` fields match the notes
- [ ] Buttons, app bar, and navigation APIs removed by the notes are replaced
- [ ] `hashValues` / `hashList` use `Object.hash` where required
- [ ] `@required` is `required` where the language version demands it
- [ ] Raw keyboard APIs use `HardwareKeyboard` where required
- [ ] Restorable and restoration APIs match the notes
- [ ] Form, dropdown, and text field signature changes from the notes are applied
- [ ] Semantics and accessibility signature changes from the notes are applied
- [ ] Impeller, shader, and rendering changes from the notes are applied or n/a
- [ ] Web renderer flags (`html`, `canvaskit`, `skwasm`) match what this SDK still accepts
- [ ] Wasm dry run considered when the app ships web, or n/a

## Pub solve

- [ ] `pub get` succeeds on the new SDK for every package in the upgrade
- [ ] `pub upgrade` was not used to drag unrelated packages forward
- [ ] Receipt still satisfies every wish list (`pub get` does not rewrite it again)
- [ ] Lock checksums are present for hosted packages
- [ ] Lock `sdks` entry matches this Flutter's Dart version
- [ ] Direct dependencies still resolve
- [ ] Transitive dependencies still resolve to one version each
- [ ] Dev and example dependencies still resolve for each library's CI
- [ ] Path dependencies still exist on disk
- [ ] Git dependencies still resolve at the pinned ref
- [ ] Hosted URLs still point at the intended host (pub.dev or the private host)
- [ ] `dependency_overrides` are still necessary; temporary path overrides are named as temporary
- [ ] No override hides a solve failure that should be a package release
- [ ] Private hosted packages solve when credentials are available
- [ ] When private credentials are absent, the gap is reported and not faked
- [ ] A dependency that is not on the shelf yet is listed as a blocker, not replaced with "any"
- [ ] Prerelease versions were not selected by a stable constraint
- [ ] `publish_to: none` apps were not prepared as publishes
- [ ] Workspace / melos resolution still selects one SDK for the whole workspace

## Semver and order

- [ ] Each touched library is classified: patch, minor, or major, from its own API and ranges
- [ ] A narrowed range or a broken public signature is a major (or a 0.x minor break)
- [ ] A widen that still compiles on the old SDK is not a major
- [ ] Exported types from a dependency that moved major are treated as a break
- [ ] Dev-dependency version that is not on the shelf is ordered after that publish
- [ ] Library-dependency version that is not on the shelf is ordered after that publish
- [ ] Packages that still solve on today's shelf are ordered before packages that need them
- [ ] The app receipt is last
- [ ] The app receipt names hosted versions, not `path:`, unless the user asked to keep a local override
- [ ] Example apps of libraries solve on the new SDK
- [ ] Changelog or version in `pubspec.yaml` matches the chosen bump

## Analyzer, format, codegen

- [ ] `flutter analyze` (or the repo's analyzer command) is clean for every touched package
- [ ] Format matches the repo's formatter (`dart format` dry run, or the repo equivalent)
- [ ] `build_runner` output was regenerated where generated files are committed
- [ ] `freezed`, `json_serializable`, `riverpod_generator`, `go_router_builder`, `mockito`, and `l10n` outputs match the new SDK or are n/a
- [ ] Custom lints and `analysis_options.yaml` includes still resolve
- [ ] `flutter_lints` or the repo lint package still resolves on this SDK

## Tests that already exist

- [ ] Existing unit tests were run when the repo's rules allow it
- [ ] Existing widget tests were run when the rules allow it
- [ ] Existing integration and golden tests were run when the rules allow it, or the skip is stated
- [ ] No new tests were added unless the user asked
- [ ] Golden failures are either updated because the rendering change is intended, or left as a fail

## Android

- [ ] `compileSdk`, `minSdk`, `targetSdk` meet this Flutter's requirements, or n/a
- [ ] Android Gradle Plugin, Gradle wrapper, and Kotlin versions meet the requirements, or n/a
- [ ] Java / JDK version CI uses meets the requirements, or n/a
- [ ] NDK version meets the requirements, or n/a
- [ ] Embedding is the one this SDK still builds (v2), or n/a
- [ ] Desugaring and core library desugaring still match, or n/a
- [ ] R8 / ProGuard rules still match, or n/a
- [ ] `GeneratedPluginRegistrant` and `.flutter-plugins` are consistent, or n/a
- [ ] Flavors and `applicationId` still build, or n/a

## iOS and macOS

- [ ] Deployment target meets this Flutter's minimum, or n/a
- [ ] Xcode version CI uses is one this Flutter supports, or n/a
- [ ] Swift version meets the requirement, or n/a
- [ ] `Podfile.lock` was updated from a clean `pod install`, or n/a
- [ ] `use_frameworks!` and permission macros still match the plugins, or n/a
- [ ] Bitcode setting matches what this SDK expects, or n/a
- [ ] macOS deployment target updated, or n/a

## Windows and Linux

- [ ] Windows CMake / NuGet plugin build still configures, or n/a
- [ ] Linux CMake and system library notes from the release still hold, or n/a

## Web

- [ ] `flutter build web` or the repo's web build command succeeds, when the app ships web
- [ ] `index.html` base href, bootstrap, and service worker match this SDK's template changes
- [ ] `dart:html` leftovers are gone
- [ ] CORS and hosted-script assumptions still hold

## Assets, plugins, native code

- [ ] Assets declared in `pubspec.yaml` still exist
- [ ] Fonts and shaders still declare and load
- [ ] Federated plugins have an implementation for each platform the app ships
- [ ] FFI and native-asset hooks still build on this SDK, or n/a
- [ ] Plugin registrant commits, if the repo commits them, were regenerated

## CI and security

- [ ] CI uses the same Flutter version as the local pin
- [ ] CI cache keys that include the Flutter version were considered
- [ ] The diff contains no tokens, keystores, or `pub-tokens.json`
- [ ] Private host credentials stay in CI secrets, not in the repo
- [ ] A fork pull request cannot receive those secrets
- [ ] No publish, tag, or merge was performed
- [ ] Draft PR text, when a PR was requested, states the order and which receipt is still waiting

## Report

- [ ] Old version, new version, and patch/minor/major are stated
- [ ] Each applied breaking change names the file
- [ ] Release order names why each package sits in that slot
- [ ] App receipt is either solved on the host or waiting on listed publishes
- [ ] Skipped tests and unopened PRs are listed
