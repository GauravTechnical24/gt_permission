import 'package:permission_handler/permission_handler.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

class PermissionHandlerUtil {
  // ====================================================================
  // SINGLETON PATTERN
  // ====================================================================

  PermissionHandlerUtil._();
  static final PermissionHandlerUtil _instance = PermissionHandlerUtil._();

  /// Get the singleton instance of PermissionHandlerUtil
  static PermissionHandlerUtil get instance => _instance;

  // ====================================================================
  // HELPER METHODS
  // ====================================================================

  Future<int> _getAndroidSdkInt() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      return androidInfo.version.sdkInt;
    }
    return 0;
  }

  // ====================================================================
  // CORE PERMISSION CHECKING METHODS
  // ====================================================================

  /// Check if a single permission is currently granted
  ///
  /// Returns `true` if the permission is granted, `false` otherwise
  ///
  /// Example:
  /// ```dart
  /// bool hasCamera = await PermissionHandlerUtil.instance.isPermissionGranted(Permission.camera);
  /// if (hasCamera) {
  ///   // Open camera
  /// }
  /// ```
  Future<bool> isPermissionGranted(Permission permission) async {
    final status = await permission.status;
    return status.isGranted;
  }

  /// Check if a permission is permanently denied
  ///
  /// Returns `true` if the user has permanently denied the permission.
  ///
  /// **Android:** User selected "Don't ask again"
  /// **iOS:** User denied and must enable in Settings
  ///
  /// Example:
  /// ```dart
  /// if (await PermissionHandlerUtil.instance.isPermissionPermanentlyDenied(Permission.camera)) {
  ///   // Show dialog to open settings
  ///   await PermissionHandlerUtil.instance.openAppSettings();
  /// }
  /// ```
  Future<bool> isPermissionPermanentlyDenied(Permission permission) async {
    final status = await permission.status;
    return status.isPermanentlyDenied;
  }

  /// Check if a permission is restricted (iOS only)
  ///
  /// Returns `true` if permission is restricted by parental controls or
  /// device management policies
  Future<bool> isPermissionRestricted(Permission permission) async {
    final status = await permission.status;
    return status.isRestricted;
  }

  /// Check if a permission has limited access (iOS 14+ for photos)
  ///
  /// Returns `true` if user granted limited photo library access
  Future<bool> isPermissionLimited(Permission permission) async {
    final status = await permission.status;
    return status.isLimited;
  }

  /// Get the current status of a permission
  ///
  /// Returns one of:
  /// - `PermissionStatus.granted`: Permission is granted
  /// - `PermissionStatus.denied`: Permission is denied but can be requested
  /// - `PermissionStatus.restricted`: Permission is restricted (iOS only)
  /// - `PermissionStatus.limited`: Limited access granted (iOS 14+ photos)
  /// - `PermissionStatus.permanentlyDenied`: User must enable in settings
  /// - `PermissionStatus.provisional`: Provisional authorization (iOS notifications)
  ///
  /// Example:
  /// ```dart
  /// final status = await PermissionHandlerUtil.instance.getPermissionStatus(Permission.location);
  /// switch (status) {
  ///   case PermissionStatus.granted:
  ///     // Use location
  ///     break;
  ///   case PermissionStatus.permanentlyDenied:
  ///     // Open settings
  ///     break;
  ///   default:
  ///     // Handle other cases
  /// }
  /// ```
  Future<PermissionStatus> getPermissionStatus(Permission permission) async {
    return await permission.status;
  }

  // ====================================================================
  // SERVICE STATUS METHODS
  // ====================================================================

  /// Check if location services are enabled on the device
  ///
  /// Returns `true` if location services are ON in device settings
  ///
  /// **Note:** This is different from permission status. Location services
  /// must be enabled for location permissions to work.
  ///
  /// Example:
  /// ```dart
  /// if (!await PermissionHandlerUtil.instance.isLocationServiceEnabled()) {
  ///   // Show message: "Please enable location services in device settings"
  /// }
  /// ```
  Future<bool> isLocationServiceEnabled() async {
    return await Permission.location.serviceStatus.isEnabled;
  }

  /// Check if a specific service associated with a permission is enabled
  ///
  /// Applicable for permissions with associated services like:
  /// - Location
  /// - Bluetooth
  /// - Notification
  // Future<ServiceStatus> getServiceStatus(Permission permission) async {
  //   return await permission.serviceStatus;
  // }

  // ====================================================================
  // CORE PERMISSION REQUEST METHODS
  // ====================================================================

  /// Request a single permission
  ///
  /// Handles all edge cases:
  /// - Already granted → Returns granted immediately
  /// - Permanently denied → Returns permanently denied (no dialog shown)
  /// - Otherwise → Shows permission dialog
  ///
  /// Returns the resulting `PermissionStatus`
  ///
  /// Example:
  /// ```dart
  /// final status = await PermissionHandlerUtil.instance.requestPermission(Permission.camera);
  /// if (status.isGranted) {
  ///   // Use camera
  /// }
  /// ```
  Future<PermissionStatus> requestPermission(Permission permission) async {
    // Check if already granted
    if (await isPermissionGranted(permission)) {
      return PermissionStatus.granted;
    }

    // Check if permanently denied
    if (await isPermissionPermanentlyDenied(permission)) {
      return PermissionStatus.permanentlyDenied;
    }

    // Request permission
    return await permission.request();
  }

  /// Request multiple permissions at once
  ///
  /// More efficient than requesting permissions one by one.
  /// Returns a Map of Permission to PermissionStatus.
  ///
  /// Example:
  /// ```dart
  /// final statuses = await PermissionHandlerUtil.instance.requestMultiplePermissions([
  ///   Permission.camera,
  ///   Permission.microphone,
  ///   Permission.storage,
  /// ]);
  ///
  /// bool allGranted = statuses.values.every((status) => status.isGranted);
  /// ```
  Future<Map<Permission, PermissionStatus>> requestMultiplePermissions(
    List<Permission> permissions,
  ) async {
    return await permissions.request();
  }

  /// Check if all specified permissions are granted
  ///
  /// Returns `true` only if ALL permissions are granted
  ///
  /// Example:
  /// ```dart
  /// bool allGranted = await PermissionHandlerUtil.instance.areAllPermissionsGranted([
  ///   Permission.camera,
  ///   Permission.microphone,
  /// ]);
  /// ```
  Future<bool> areAllPermissionsGranted(List<Permission> permissions) async {
    for (var permission in permissions) {
      if (!await isPermissionGranted(permission)) {
        return false;
      }
    }
    return true;
  }

  /// Check if we should show permission rationale (Android only)
  ///
  /// Returns `true` if Android suggests showing an explanation to the user
  /// before requesting the permission again.
  ///
  /// **Android only** - Always returns `false` on iOS
  ///
  /// Example:
  /// ```dart
  /// if (await PermissionHandlerUtil.instance.shouldShowRequestRationale(Permission.camera)) {
  ///   // Show explanation dialog before requesting
  /// }
  /// ```
  Future<bool> shouldShowRequestRationale(Permission permission) async {
    if (Platform.isAndroid) {
      return await permission.shouldShowRequestRationale;
    }
    return false;
  }

  /// Open the app's settings page
  ///
  /// Useful when a permission is permanently denied and user must
  /// enable it manually in settings.
  ///
  /// Returns `true` if settings were opened successfully
  ///
  /// Example:
  /// ```dart
  /// await PermissionHandlerUtil.instance.openAppSettings();
  /// ```
  Future<bool> openAppSettings() async {
    return await ph.openAppSettings();
  }

  // ====================================================================
  // SPECIFIC PERMISSION REQUEST METHODS WITH RESULT OBJECTS
  // ====================================================================

  /// Request camera permission
  ///
  /// Returns a `PermissionRequestResult` with detailed information
  ///
  /// Example:
  /// ```dart
  /// final result = await PermissionHandlerUtil.instance.requestCameraPermission();
  /// if (result.isGranted) {
  ///   // Open camera
  /// } else if (result.shouldOpenSettings) {
  ///   // Show settings dialog
  /// }
  /// ```
  Future<PermissionRequestResult> requestCameraPermission() async {
    return await _handlePermissionRequest(Permission.camera, 'Camera');
  }

  /// Request microphone permission
  Future<PermissionRequestResult> requestMicrophonePermission() async {
    return await _handlePermissionRequest(Permission.microphone, 'Microphone');
  }

  /// Request location permission (foreground/when in use)
  ///
  /// **Important:** On Android 10+, this only grants foreground location.
  /// Use `requestLocationAlwaysPermission()` for background location.
  Future<PermissionRequestResult> requestLocationPermission() async {
    return await _handlePermissionRequest(Permission.location, 'Location');
  }

  /// Request location when in use permission (iOS)
  ///
  /// More specific than general location permission for iOS apps
  Future<PermissionRequestResult> requestLocationWhenInUsePermission() async {
    return await _handlePermissionRequest(
      Permission.locationWhenInUse,
      'Location When In Use',
    );
  }

  /// Request background location permission (Always Allow)
  ///
  /// **IMPORTANT TWO-STEP PROCESS:**
  /// 1. First request foreground location (locationWhenInUse)
  /// 2. Only then request background location (locationAlways)
  ///
  /// **Android 10+ (API 29+):** Separate permission required
  /// **iOS 13+:** Two-step permission flow required
  ///
  /// Example:
  /// ```dart
  /// // Step 1: Request foreground location
  /// final locationResult = await permissionUtil.requestLocationPermission();
  /// if (locationResult.isGranted) {
  ///   // Step 2: Now request background location
  ///   final bgResult = await permissionUtil.requestLocationAlwaysPermission();
  ///   if (bgResult.isGranted) {
  ///     // Background location granted
  ///   }
  /// }
  /// ```
  Future<PermissionRequestResult> requestLocationAlwaysPermission() async {
    // First ensure foreground location is granted
    if (Platform.isAndroid) {
      final locationStatus = await Permission.location.status;
      if (!locationStatus.isGranted) {
        return PermissionRequestResult(
          status: locationStatus,
          isGranted: false,
          isDenied: true,
          isPermanentlyDenied: locationStatus.isPermanentlyDenied,
          message:
              'Foreground location must be granted first before requesting background location.',
        );
      }
    } else if (Platform.isIOS) {
      final locationWhenInUseStatus = await Permission.locationWhenInUse.status;
      if (!locationWhenInUseStatus.isGranted) {
        return PermissionRequestResult(
          status: locationWhenInUseStatus,
          isGranted: false,
          isDenied: true,
          isPermanentlyDenied: locationWhenInUseStatus.isPermanentlyDenied,
          message:
              'Location When In Use must be granted first before requesting Always location.',
        );
      }
    }

    return await _handlePermissionRequest(
      Permission.locationAlways,
      'Background Location',
    );
  }

  /// Request storage permission with version-specific handling
  ///
  /// **Android version-specific behavior:**
  /// - **Android 13+ (API 33+):** Returns denied/invalid message. Use `requestPhotosPermission()`, etc.
  /// - **Android 10-12 (API 29-32):** Scoped storage
  /// - **Android 9 and below:** Traditional storage permission
  ///
  /// **iOS:** Uses photo library permission
  Future<PermissionRequestResult> requestStoragePermission() async {
    if (Platform.isIOS) {
      return await requestPhotosPermission();
    }

    if (Platform.isAndroid) {
      final sdkInt = await _getAndroidSdkInt();
      if (sdkInt >= 33) {
        return PermissionRequestResult(
          status: PermissionStatus.denied,
          isGranted: false,
          isDenied: true,
          isPermanentlyDenied: false,
          message:
              'Storage permission is deprecated on Android 13+. Use requestPhotosPermission(), requestVideosPermission(), or requestAudioPermission() instead.',
        );
      }
    }
    return await _handlePermissionRequest(Permission.storage, 'Storage');
  }

  /// Request media permission (Smart method)
  ///
  /// **Android 13+:** Requests Photos permission (common use case)
  /// **Android < 13:** Requests Storage permission
  /// **iOS:** Requests Photos permission
  Future<PermissionRequestResult> requestMediaPermission() async {
    if (Platform.isAndroid) {
      final sdkInt = await _getAndroidSdkInt();
      if (sdkInt >= 33) {
        return await requestPhotosPermission();
      } else {
        return await requestStoragePermission();
      }
    }
    return await requestPhotosPermission();
  }

  /// Request photos/images permission
  ///
  /// **Android 13+ (API 33+):** READ_MEDIA_IMAGES
  /// **iOS:** Photo library access (can be limited in iOS 14+)
  Future<PermissionRequestResult> requestPhotosPermission() async {
    return await _handlePermissionRequest(Permission.photos, 'Photos');
  }

  /// Request videos permission
  ///
  /// **Android 13+ (API 33+):** READ_MEDIA_VIDEO
  /// **iOS:** Uses photos permission (no separate video permission)
  Future<PermissionRequestResult> requestVideosPermission() async {
    if (Platform.isIOS) {
      return await requestPhotosPermission();
    }
    return await _handlePermissionRequest(Permission.videos, 'Videos');
  }

  /// Request audio/music permission
  ///
  /// **Android 13+ (API 33+):** READ_MEDIA_AUDIO
  /// **iOS:** Media library (Apple Music) permission
  Future<PermissionRequestResult> requestAudioPermission() async {
    return await _handlePermissionRequest(Permission.audio, 'Audio');
  }

  /// Request contacts permission
  Future<PermissionRequestResult> requestContactsPermission() async {
    return await _handlePermissionRequest(Permission.contacts, 'Contacts');
  }

  /// Request calendar permission
  Future<PermissionRequestResult> requestCalendarPermission() async {
    return await _handlePermissionRequest(
      Permission.calendarFullAccess,
      'Calendar',
    );
  }

  /// Request reminders permission (iOS)
  ///
  /// **iOS only** - Returns granted on Android
  Future<PermissionRequestResult> requestRemindersPermission() async {
    if (Platform.isIOS) {
      return await _handlePermissionRequest(Permission.reminders, 'Reminders');
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Reminders permission not applicable on Android',
    );
  }

  /// Request notification permission
  ///
  /// **Android 13+ (API 33+):** POST_NOTIFICATIONS runtime permission required
  /// **Android 12 and below:** Notifications enabled by default
  /// **iOS:** Required for push notifications
  Future<PermissionRequestResult> requestNotificationPermission() async {
    return await _handlePermissionRequest(
      Permission.notification,
      'Notifications',
    );
  }

  /// Request Bluetooth permission with version-specific handling
  ///
  /// **Android 12+ (API 31+):** Requests Scan and Connect permissions
  /// **Android < 12:** Requests legacy Bluetooth permission
  Future<PermissionRequestResult> requestBluetoothPermission() async {
    if (Platform.isAndroid) {
      final sdkInt = await _getAndroidSdkInt();
      if (sdkInt >= 31) {
        // Request both Scan and Connect for Android 12+
        Map<Permission, PermissionStatus> statuses = await [
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
        ].request();

        final scanStatus = statuses[Permission.bluetoothScan]!;
        final connectStatus = statuses[Permission.bluetoothConnect]!;

        if (scanStatus.isGranted && connectStatus.isGranted) {
          return PermissionRequestResult(
            status: PermissionStatus.granted,
            isGranted: true,
            isDenied: false,
            isPermanentlyDenied: false,
            message: 'Bluetooth permissions granted',
          );
        } else {
          return PermissionRequestResult(
            status: PermissionStatus.denied,
            isGranted: false,
            isDenied: true,
            isPermanentlyDenied: scanStatus.isPermanentlyDenied ||
                connectStatus.isPermanentlyDenied,
            message: 'Bluetooth permissions denied',
          );
        }
      }
    }
    return await _handlePermissionRequest(Permission.bluetooth, 'Bluetooth');
  }

  /// Request Bluetooth scan permission (Android 12+ / API 31+)
  Future<PermissionRequestResult> requestBluetoothScanPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.bluetoothScan,
        'Bluetooth Scan',
      );
    }
    return await requestBluetoothPermission();
  }

  /// Request Bluetooth connect permission (Android 12+ / API 31+)
  Future<PermissionRequestResult> requestBluetoothConnectPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.bluetoothConnect,
        'Bluetooth Connect',
      );
    }
    return await requestBluetoothPermission();
  }

  /// Request Bluetooth advertise permission (Android 12+ / API 31+)
  Future<PermissionRequestResult> requestBluetoothAdvertisePermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.bluetoothAdvertise,
        'Bluetooth Advertise',
      );
    }
    return await requestBluetoothPermission();
  }

  /// Request phone permission (Android only)
  ///
  /// Includes: READ_PHONE_STATE, CALL_PHONE, READ_CALL_LOG, etc.
  Future<PermissionRequestResult> requestPhonePermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(Permission.phone, 'Phone');
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Phone permission not required on iOS',
    );
  }

  /// Request SMS permission (Android only)
  Future<PermissionRequestResult> requestSmsPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(Permission.sms, 'SMS');
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'SMS permission not required on iOS',
    );
  }

  /// Request body sensors permission (Android)
  ///
  /// Used for heart rate monitors and other body sensors
  Future<PermissionRequestResult> requestSensorsPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(Permission.sensors, 'Sensors');
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Sensors permission not required on iOS',
    );
  }

  /// Request activity recognition permission (Android 10+ / API 29+)
  ///
  /// Used for step counting and physical activity detection
  Future<PermissionRequestResult> requestActivityRecognitionPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.activityRecognition,
        'Activity Recognition',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Activity Recognition uses Motion permission on iOS',
    );
  }

  /// Request speech recognition permission
  Future<PermissionRequestResult> requestSpeechPermission() async {
    return await _handlePermissionRequest(
      Permission.speech,
      'Speech Recognition',
    );
  }

  /// Request media library permission (Apple Music on iOS)
  Future<PermissionRequestResult> requestMediaLibraryPermission() async {
    return await _handlePermissionRequest(
      Permission.mediaLibrary,
      'Media Library',
    );
  }

  /// Request app tracking transparency (iOS 14+)
  ///
  /// **iOS 14+ only** - Required for ad tracking (IDFA)
  /// **Critical:** Must be requested or app may be rejected by Apple
  Future<PermissionRequestResult> requestTrackingPermission() async {
    if (Platform.isIOS) {
      return await _handlePermissionRequest(
        Permission.appTrackingTransparency,
        'App Tracking',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'App Tracking Transparency is iOS only',
    );
  }

  /// Request system alert window permission (Android)
  ///
  /// Required for displaying overlays on top of other apps
  /// **Note:** This opens settings directly, doesn't show a dialog
  Future<PermissionRequestResult> requestSystemAlertWindowPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.systemAlertWindow,
        'System Alert Window',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'System Alert Window is Android only',
    );
  }

  /// Request install packages permission (Android)
  ///
  /// Required for installing APKs programmatically
  /// **Note:** This opens settings directly
  Future<PermissionRequestResult> requestInstallPackagesPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.requestInstallPackages,
        'Install Packages',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Install Packages is Android only',
    );
  }

  /// Request access notification policy permission (Android)
  ///
  /// Required for Do Not Disturb access
  Future<PermissionRequestResult>
      requestAccessNotificationPolicyPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.accessNotificationPolicy,
        'Notification Policy',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Notification Policy is Android only',
    );
  }

  /// Request ignore battery optimizations permission (Android)
  ///
  /// Prevents app from being killed by battery optimization
  Future<PermissionRequestResult>
      requestIgnoreBatteryOptimizationsPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.ignoreBatteryOptimizations,
        'Ignore Battery Optimizations',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Battery Optimizations is Android only',
    );
  }

  /// Request critical alerts permission (iOS 12+)
  ///
  /// Allows notifications to override Do Not Disturb and silent mode
  Future<PermissionRequestResult> requestCriticalAlertsPermission() async {
    if (Platform.isIOS) {
      return await _handlePermissionRequest(
        Permission.criticalAlerts,
        'Critical Alerts',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Critical Alerts is iOS only',
    );
  }

  /// Request access media location permission (Android 10+ / API 29+)
  ///
  /// Required to access location metadata in photos
  Future<PermissionRequestResult> requestAccessMediaLocationPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.accessMediaLocation,
        'Media Location',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Media Location is Android only',
    );
  }

  /// Request nearby Wi-Fi devices permission (Android 13+ / API 33+)
  ///
  /// Required for discovering nearby devices via Wi-Fi
  Future<PermissionRequestResult> requestNearbyWifiDevicesPermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.nearbyWifiDevices,
        'Nearby WiFi Devices',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Nearby WiFi Devices is Android only',
    );
  }

  /// Request manage external storage permission (Android 11+ / API 30+)
  ///
  /// **Special permission** - Requires Google Play approval
  /// Grants broad file system access
  Future<PermissionRequestResult>
      requestManageExternalStoragePermission() async {
    if (Platform.isAndroid) {
      return await _handlePermissionRequest(
        Permission.manageExternalStorage,
        'Manage External Storage',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Manage External Storage is Android only',
    );
  }

  /// Request add-only photo library permission (iOS 14+)
  ///
  /// Allows saving photos to the library without reading existing photos.
  Future<PermissionRequestResult> requestPhotosAddOnlyPermission() async {
    if (Platform.isIOS) {
      return await _handlePermissionRequest(
        Permission.photosAddOnly,
        'Photos (Add Only)',
      );
    }
    return await requestPhotosPermission();
  }

  /// Request full calendar access permission (iOS 17+ / Android)
  ///
  /// Required on iOS 17+ for reading and writing calendar events.
  Future<PermissionRequestResult> requestCalendarFullAccessPermission() async {
    return await _handlePermissionRequest(
      Permission.calendarFullAccess,
      'Calendar Full Access',
    );
  }

  /// Request write-only calendar access permission (iOS 17+ / Android)
  ///
  /// Allows creating calendar events without reading existing events.
  Future<PermissionRequestResult> requestCalendarWriteOnlyPermission() async {
    return await _handlePermissionRequest(
      Permission.calendarWriteOnly,
      'Calendar Write Only',
    );
  }

  /// Request schedule exact alarm permission (Android 12+ / API 31+)
  ///
  /// Required for scheduling exact alarms and time-critical reminders.
  Future<PermissionRequestResult> requestScheduleExactAlarmPermission() async {
    if (Platform.isAndroid) {
      final sdkInt = await _getAndroidSdkInt();
      if (sdkInt >= 31) {
        return await _handlePermissionRequest(
          Permission.scheduleExactAlarm,
          'Schedule Exact Alarm',
        );
      }
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Exact alarm scheduling is granted on this platform/version',
    );
  }

  /// Request always-on body sensors permission (Android 13+ / API 33+)
  ///
  /// Required to read body sensor data in the background.
  Future<PermissionRequestResult> requestSensorsAlwaysPermission() async {
    if (Platform.isAndroid) {
      final sdkInt = await _getAndroidSdkInt();
      if (sdkInt >= 33) {
        return await _handlePermissionRequest(
          Permission.sensorsAlways,
          'Sensors Always',
        );
      }
      return await requestSensorsPermission();
    }
    return await requestSensorsPermission();
  }

  /// Request Siri / Assistant permission (iOS)
  Future<PermissionRequestResult> requestAssistantPermission() async {
    if (Platform.isIOS) {
      return await _handlePermissionRequest(
        Permission.assistant,
        'Assistant',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Assistant permission is iOS only',
    );
  }

  /// Check or request background app refresh permission (iOS)
  Future<PermissionRequestResult> requestBackgroundRefreshPermission() async {
    if (Platform.isIOS) {
      return await _handlePermissionRequest(
        Permission.backgroundRefresh,
        'Background Refresh',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message: 'Background Refresh is iOS only',
    );
  }

  /// Request local network access permission (iOS 14+)
  ///
  /// Required on iOS to discover and communicate with devices on the local network.
  Future<PermissionRequestResult> requestAccessLocalNetworkPermission() async {
    if (Platform.isIOS) {
      return await _handlePermissionRequest(
        Permission.accessLocalNetwork,
        'Local Network',
      );
    }
    return PermissionRequestResult(
      status: PermissionStatus.granted,
      isGranted: true,
      isDenied: false,
      isPermanentlyDenied: false,
      message:
          'Local Network permission is handled automatically on this platform',
    );
  }

  // ====================================================================
  // INTERNAL HELPER METHODS
  // ====================================================================

  /// Internal method to handle permission requests with consistent behavior
  ///
  /// Provides standardized error handling and result generation
  Future<PermissionRequestResult> _handlePermissionRequest(
    Permission permission,
    String permissionName,
  ) async {
    try {
      // Check current status
      final currentStatus = await permission.status;

      // Already granted
      if (currentStatus.isGranted) {
        return PermissionRequestResult(
          status: currentStatus,
          isGranted: true,
          isDenied: false,
          isPermanentlyDenied: false,
          isRestricted: false,
          isLimited: false,
          message: '$permissionName permission already granted',
        );
      }

      // Permanently denied
      if (currentStatus.isPermanentlyDenied) {
        return PermissionRequestResult(
          status: currentStatus,
          isGranted: false,
          isDenied: true,
          isPermanentlyDenied: true,
          isRestricted: false,
          isLimited: false,
          message:
              '$permissionName permission is permanently denied. Please enable it in app settings.',
        );
      }

      // Restricted (iOS only)
      if (currentStatus.isRestricted) {
        return PermissionRequestResult(
          status: currentStatus,
          isGranted: false,
          isDenied: true,
          isPermanentlyDenied: false,
          isRestricted: true,
          isLimited: false,
          message:
              '$permissionName permission is restricted by device policies or parental controls.',
        );
      }

      // Limited (iOS photos)
      if (currentStatus.isLimited) {
        return PermissionRequestResult(
          status: currentStatus,
          isGranted: true, // Limited is considered granted
          isDenied: false,
          isPermanentlyDenied: false,
          isRestricted: false,
          isLimited: true,
          message: '$permissionName permission granted with limited access.',
        );
      }

      // Request the permission
      final newStatus = await permission.request();

      return PermissionRequestResult(
        status: newStatus,
        isGranted: newStatus.isGranted || newStatus.isLimited,
        isDenied: newStatus.isDenied,
        isPermanentlyDenied: newStatus.isPermanentlyDenied,
        isRestricted: newStatus.isRestricted,
        isLimited: newStatus.isLimited,
        message: _getPermissionMessage(permissionName, newStatus),
      );
    } catch (e) {
      // Handle any errors during permission request
      return PermissionRequestResult(
        status: PermissionStatus.denied,
        isGranted: false,
        isDenied: true,
        isPermanentlyDenied: false,
        isRestricted: false,
        isLimited: false,
        message: 'Error requesting $permissionName permission: $e',
      );
    }
  }

  /// Generate user-friendly messages based on permission status
  String _getPermissionMessage(String permissionName, PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return '$permissionName permission granted successfully';
      case PermissionStatus.denied:
        return '$permissionName permission was denied';
      case PermissionStatus.restricted:
        return '$permissionName permission is restricted. This may be due to parental controls or device management policies.';
      case PermissionStatus.limited:
        return '$permissionName permission granted with limited access. You can grant full access in Settings.';
      case PermissionStatus.permanentlyDenied:
        return '$permissionName permission is permanently denied. Please enable it manually in app settings.';
      case PermissionStatus.provisional:
        return '$permissionName permission granted provisionally (iOS notifications)';
    }
  }

  // ====================================================================
  // PERMISSION EXPLANATION METHODS
  // ====================================================================

  /// Get a user-friendly explanation for why a permission is needed
  ///
  /// Returns a clear, concise explanation that you can show to users
  ///
  /// Example:
  /// ```dart
  /// String explanation = PermissionHandlerUtil.instance.getPermissionExplanation(Permission.camera);
  /// // Returns: "Camera access is needed to take photos and videos."
  ///
  /// showDialog(
  ///   context: context,
  ///   builder: (context) => AlertDialog(
  ///     title: Text('Permission Required'),
  ///     content: Text(explanation),
  ///     actions: [/* ... */],
  ///   ),
  /// );
  /// ```
  String getPermissionExplanation(Permission permission) {
    final explanations = {
      Permission.calendarFullAccess:
          'Calendar access is needed to create and manage events in your calendar.',
      Permission.camera:
          'Camera access is needed to take photos and record videos.',
      Permission.contacts:
          'Contacts access is needed to read and save contact information.',
      Permission.location:
          'Location access is needed to show nearby places and provide location-based services.',
      Permission.locationAlways:
          'Background location access allows the app to track your location even when the app is not in use. This is needed for continuous location services.',
      Permission.locationWhenInUse:
          'Location access is needed while using the app to show nearby places and provide location-based services.',
      Permission.mediaLibrary:
          'Media library access is needed to play music from your Apple Music library.',
      Permission.microphone:
          'Microphone access is needed to record audio and enable voice features.',
      Permission.phone:
          'Phone access is needed to make calls and access phone state information.',
      Permission.photos:
          'Photo library access is needed to select and save photos.',
      Permission.reminders:
          'Reminders access is needed to create and manage your reminders.',
      Permission.sensors:
          'Sensors access is needed to read data from body sensors like heart rate monitors.',
      Permission.sms: 'SMS access is needed to send and read text messages.',
      Permission.speech:
          'Speech recognition access is needed to convert speech to text.',
      Permission.storage:
          'Storage access is needed to read and write files on your device.',
      Permission.ignoreBatteryOptimizations:
          'Battery optimization exception is needed to keep the app running in the background.',
      Permission.notification:
          'Notification permission is needed to send you important updates and alerts.',
      Permission.accessNotificationPolicy:
          'Notification policy access is needed to manage Do Not Disturb settings.',
      Permission.bluetoothScan:
          'Bluetooth scan permission is needed to discover nearby Bluetooth devices.',
      Permission.bluetoothAdvertise:
          'Bluetooth advertise permission is needed to make your device discoverable to other Bluetooth devices.',
      Permission.bluetoothConnect:
          'Bluetooth connect permission is needed to connect with paired Bluetooth devices.',
      Permission.manageExternalStorage:
          'Manage external storage permission is needed for broad file system access.',
      Permission.systemAlertWindow:
          'Display over other apps permission is needed to show floating windows.',
      Permission.requestInstallPackages:
          'Install packages permission is needed to install applications.',
      Permission.appTrackingTransparency:
          'Tracking permission helps us deliver personalized ads and content.',
      Permission.criticalAlerts:
          'Critical alerts permission allows important notifications to bypass Do Not Disturb.',
      Permission.accessMediaLocation:
          'Media location permission is needed to read location information from photos and videos.',
      Permission.activityRecognition:
          'Activity recognition permission is needed to detect your physical activity like walking or running.',
      Permission.nearbyWifiDevices:
          'Nearby Wi-Fi devices permission is needed to discover and connect to nearby devices.',
      Permission.videos:
          'Video library access is needed to select and save videos.',
      Permission.audio:
          'Audio library access is needed to play and manage audio files.',
      Permission.bluetooth:
          'Bluetooth access is needed to connect with nearby devices.',
      Permission.photosAddOnly:
          'Photo library add-only access is needed to save photos without reading your library.',
      Permission.calendarWriteOnly:
          'Write-only calendar access is needed to add new events to your calendar.',
      Permission.scheduleExactAlarm:
          'Exact alarm permission is needed to trigger time-sensitive reminders accurately.',
      Permission.sensorsAlways:
          'Background body sensors permission is needed to monitor sensor data continuously.',
      Permission.assistant:
          'Assistant permission is needed to integrate with Siri and voice shortcuts.',
      Permission.backgroundRefresh:
          'Background refresh permission is needed to keep content updated in the background.',
      Permission.accessLocalNetwork:
          'Local network access is needed to discover and connect to devices on your Wi-Fi network.',
    };

    return explanations[permission] ??
        'This permission is required for the app to function properly.';
  }

  /// Get all permissions with their current status
  ///
  /// Useful for debugging or showing a permissions status screen
  ///
  /// Example:
  /// ```dart
  /// Map<Permission, PermissionStatus> statuses = await PermissionHandlerUtil.instance.getAllPermissionStatuses([
  ///   Permission.camera,
  ///   Permission.microphone,
  ///   Permission.location,
  /// ]);
  ///
  /// statuses.forEach((permission, status) {
  ///   print('$permission: $status');
  /// });
  /// ```
  Future<Map<Permission, PermissionStatus>> getAllPermissionStatuses(
    List<Permission> permissions,
  ) async {
    final Map<Permission, PermissionStatus> statuses = {};
    for (var permission in permissions) {
      statuses[permission] = await permission.status;
    }
    return statuses;
  }
}

// ====================================================================
// RESULT CLASS
// ====================================================================

/// Comprehensive result object for permission requests
///
/// Contains all information about a permission request outcome,
/// including status, flags, and user-friendly messages.
class PermissionRequestResult {
  /// The permission status after the request
  final PermissionStatus status;

  /// True if permission is granted (or limited on iOS photos)
  final bool isGranted;

  /// True if permission was denied
  final bool isDenied;

  /// True if permission is permanently denied (user must go to settings)
  final bool isPermanentlyDenied;

  /// True if permission is restricted by device policies (iOS)
  final bool isRestricted;

  /// True if permission has limited access (iOS 14+ photos)
  final bool isLimited;

  /// User-friendly message describing the result
  final String message;

  PermissionRequestResult({
    required this.status,
    required this.isGranted,
    required this.isDenied,
    required this.isPermanentlyDenied,
    this.isRestricted = false,
    this.isLimited = false,
    this.message = '',
  });

  /// Check if app settings should be opened
  ///
  /// Returns true when permission is permanently denied and
  /// user must enable it manually in settings
  bool get shouldOpenSettings => isPermanentlyDenied;

  /// Check if permission can be requested again
  ///
  /// Returns true if permission was denied but not permanently
  bool get canRequestAgain => isDenied && !isPermanentlyDenied;

  @override
  String toString() {
    return 'PermissionRequestResult('
        'status: $status, '
        'isGranted: $isGranted, '
        'isPermanentlyDenied: $isPermanentlyDenied, '
        'isRestricted: $isRestricted, '
        'isLimited: $isLimited, '
        'message: $message'
        ')';
  }

  /// Convert to JSON for logging or storage
  Map<String, dynamic> toJson() {
    return {
      'status': status.toString(),
      'isGranted': isGranted,
      'isDenied': isDenied,
      'isPermanentlyDenied': isPermanentlyDenied,
      'isRestricted': isRestricted,
      'isLimited': isLimited,
      'message': message,
    };
  }

  /// Open app settings directly from the result object
  Future<bool> openAppSettings() async {
    return await ph.openAppSettings();
  }
}
