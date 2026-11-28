/// GT Permission - A comprehensive Flutter permission handler utility.
///
/// This package provides:
/// - Singleton pattern for easy access throughout your app
/// - Platform-specific version handling (Android 13+, iOS 14+, etc.)
/// - Comprehensive error management with user-friendly messages
/// - Permission request result objects with detailed status info
/// - Platform-adaptive permission dialogs (Material/Cupertino)
library;

// Permission Handler Utility
export 'permission_handler/advance_permission_utils.dart'
    show PermissionHandlerUtil, PermissionRequestResult;

// Permission Dialog Utilities
export 'permission_handler/permission_dialog.dart' show PermissionDialogUtils;

// Re-export Permission enum and status helpers for convenience
export 'package:permission_handler/permission_handler.dart'
    show Permission, PermissionStatus, PermissionStatusGetters;
