# Changelog

All notable changes to this project will be documented in this file.

## [1.1.0] - 2026-11-28

### Added
- Support for 8 additional modern Android & iOS permissions:
  - `requestPhotosAddOnlyPermission` (`Permission.photosAddOnly`)
  - `requestCalendarFullAccessPermission` (`Permission.calendarFullAccess`)
  - `requestCalendarWriteOnlyPermission` (`Permission.calendarWriteOnly`)
  - `requestScheduleExactAlarmPermission` (`Permission.scheduleExactAlarm`)
  - `requestSensorsAlwaysPermission` (`Permission.sensorsAlways`)
  - `requestAssistantPermission` (`Permission.assistant`)
  - `requestBackgroundRefreshPermission` (`Permission.backgroundRefresh`)
  - `requestAccessLocalNetworkPermission` (`Permission.accessLocalNetwork`)
- Dedicated user-facing explanations in `getPermissionExplanation()` for all newly added permissions.
- Modern Material 3 example UI/UX dashboard with dynamic Light & Dark mode switching, status dashboard, and categorized permission sections.
- Android and iOS manifest/plist permission declarations in `example/`.

### Changed
- Updated repository, homepage, and issue tracker URLs in `pubspec.yaml` to `https://github.com/GauravTechnical24/gt_permission`.
- Upgraded `permission_handler` to `^13.0.0`, `device_info_plus` to `^13.0.0`, and `flutter_lints` to `^6.0.0`.
- Broadened SDK constraints to `sdk: '>=3.3.0 <4.0.0'` and `flutter: '>=3.19.0'`.
- Modernized Android Gradle configuration (AGP 9.1.1, Gradle 9.5.0, Java 17 target).

## [1.0.0] - 2025-12-27

### Added
- `PermissionHandlerUtil` - Singleton utility for permission management
  - 40+ permission request methods (camera, location, storage, etc.)
  - Platform-specific version handling (Android 13+, iOS 14+)
  - Rich `PermissionRequestResult` with detailed status and messages
  - Smart storage permission handling across Android versions
  - Background location two-step process support
  - Bluetooth permission handling for Android 12+
- `PermissionDialogUtils` - Platform-adaptive dialogs
  - Material design dialogs for Android
  - Cupertino dialogs for iOS
  - Automatic settings navigation for permanently denied permissions
- Re-exports `Permission` and `PermissionStatus` from permission_handler
