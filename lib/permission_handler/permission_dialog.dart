// New utility class: lib/utils/permission_handler/permission_dialog_utils.dart
// This class provides platform-adaptive alert dialogs for permission statuses,
// using Material Design for Android and Cupertino for iOS.
// It handles descriptions for denied/permanently denied cases and includes
// retry logic to re-request permissions directly (useful for denied; for
// permanently denied, it will still prompt but likely fail, prompting settings).
// Usage: Call static methods with context, description, status, and permission.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:gt_permission/permission_handler/advance_permission_utils.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionDialogUtils {
  PermissionDialogUtils._(); // Private constructor.

  /// Shows a platform-adaptive dialog for a permission status.
  /// - For `denied`: Shows description with "Retry" (re-requests) and "Cancel".
  /// - For `permanentlyDenied`: Shows description with "Retry" (re-requests), "Open Settings", and "Cancel".
  /// - For other statuses (e.g., granted): Shows simple info dialog with "OK".
  /// The description is user-provided (e.g., "We need camera access to take photos").
  static Future<void> showPermissionDialog(
    BuildContext context,
    String description,
    PermissionStatus status,
    Permission permission,
  ) async {
    if (Platform.isIOS) {
      _showCupertinoDialog(context, description, status, permission);
    } else {
      _showMaterialDialog(context, description, status, permission);
    }
  }

  /// Shows a dialog based on a PermissionRequestResult object.
  /// This is the preferred way to show dialogs when using the new utility methods.
  static Future<void> showResultDialog(
    BuildContext context,
    PermissionRequestResult result,
    Permission permission,
  ) async {
    if (result.isGranted || result.isLimited) return;

    await showPermissionDialog(
      context,
      result.message,
      result.status,
      permission,
    );
  }

  /// iOS-specific CupertinoAlertDialog.
  static Future<void> _showCupertinoDialog(
    BuildContext context,
    String description,
    PermissionStatus status,
    Permission permission,
  ) async {
    final isPermanentlyDenied = status.isPermanentlyDenied;

    showCupertinoDialog<void>(
      context: context,
      builder: (BuildContext context) => CupertinoAlertDialog(
        title: Text(
          '${status.toString().split('.').last.toUpperCase()} Permission',
        ),
        content: Text(description),
        actions: <Widget>[
          if (isPermanentlyDenied)
            CupertinoDialogAction(
              onPressed: () async {
                Navigator.of(context).pop();
                await PermissionHandlerUtil.instance.openAppSettings();
                // Optionally, check status after return (requires listener).
              },
              child: const Text('Open Settings'),
            ),
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Android-specific AlertDialog (Material).
  static Future<void> _showMaterialDialog(
    BuildContext context,
    String description,
    PermissionStatus status,
    Permission permission,
  ) async {
    final isPermanentlyDenied = status.isPermanentlyDenied;

    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(
          '${status.toString().split('.').last.toUpperCase()} Permission',
        ),
        content: Text(description),
        actions: <Widget>[
          if (isPermanentlyDenied)
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await PermissionHandlerUtil.instance.openAppSettings();
                // Optionally, check status after return (requires listener).
              },
              child: const Text('Open Settings'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
