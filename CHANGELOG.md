# Changelog
All notable changes to this project will be documented in this file.

## [1.2.0] - 2026-12-09
- Requires Dart SDK 3.0.0 and Flutter 3.10.0 minimum
- `Phoenix.rebirth()` works without a `context` and restarts every mounted `Phoenix`
- `Phoenix.rebirth(context)` restarts the nearest `Phoenix` above `context`, or every mounted `Phoenix` when there is none instead of throwing
- Calling `rebirth` while the tree is building waits for the frame to end instead of throwing
- Added a `const` constructor to `Phoenix`
- Removed the unused `lib/generated/i18n.dart`, which no longer compiles on current Flutter

## [1.1.1] - 2023-03-20
- Incremented the minimum dart version required
- Removed non-tested / non-compatible platforms from the platform badges

## [1.1.0] - 2022-08-23
- Updated the example project to a more recent version of the flutter SDK
- Updated the Dart SDK version to 2.17

## [1.0.0] - 2021-03-08
- Migrate to null safety
- Update minimum dart SDK version to 2.12.0
- Add a `key` param to the `Phoenix` widget [#6](https://github.com/mobiten/flutter_phoenix/issues/6)

## [0.1.0] - 2020-01-08
- Credit [@rrousselGit](https://github.com/rrousselGit) post on [stackoverflow](https://stackoverflow.com/questions/50115311/flutter-how-to-force-an-application-restart-in-production-mode)

## [0.0.1] - 2019-12-29
- Initial release
