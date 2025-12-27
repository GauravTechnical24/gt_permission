# Changelog

All notable changes to this project will be documented in this file.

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
