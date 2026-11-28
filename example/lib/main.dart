import 'package:flutter/material.dart';
import 'package:gt_permission/gt_permission.dart';

void main() {
  runApp(const MyApp());
}

/// Global theme notifier for toggling between light and dark modes.
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.system);

/// Root application widget for GT Permission Example.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, currentMode, _) {
        return MaterialApp(
          title: 'GT Permission Example',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF7C3AED),
              brightness: Brightness.light,
            ),
            cardTheme: CardThemeData(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFA78BFA),
              brightness: Brightness.dark,
            ),
            cardTheme: CardThemeData(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
              ),
            ),
          ),
          home: const PermissionExampleScreen(),
        );
      },
    );
  }
}

/// Interactive showcase screen demonstrating version-aware permission requests.
class PermissionExampleScreen extends StatefulWidget {
  const PermissionExampleScreen({super.key});

  @override
  State<PermissionExampleScreen> createState() =>
      _PermissionExampleScreenState();
}

class _PermissionExampleScreenState extends State<PermissionExampleScreen> {
  final PermissionHandlerUtil _util = PermissionHandlerUtil.instance;
  String _selectedName = 'Ready';
  PermissionRequestResult? _lastResult;

  Future<void> _handleRequest(
    String name,
    Future<PermissionRequestResult> Function() action, {
    Permission? permissionForDialog,
  }) async {
    final result = await action();
    if (!mounted) return;
    setState(() {
      _selectedName = name;
      _lastResult = result;
    });

    if (permissionForDialog != null && !result.isGranted && !result.isLimited) {
      await PermissionDialogUtils.showResultDialog(
        context,
        result,
        permissionForDialog,
      );
    }
  }

  Future<void> _requestBatch() async {
    final statuses = await _util.requestMultiplePermissions([
      Permission.camera,
      Permission.microphone,
    ]);
    if (!mounted) return;
    final allGranted =
        statuses.values.every((s) => s == PermissionStatus.granted);
    setState(() {
      _selectedName = 'Camera & Microphone Batch';
      _lastResult = PermissionRequestResult(
        status: allGranted ? PermissionStatus.granted : PermissionStatus.denied,
        isGranted: allGranted,
        isDenied: !allGranted,
        isPermanentlyDenied:
            statuses.values.any((s) => s == PermissionStatus.permanentlyDenied),
        message: allGranted
            ? 'All batch permissions granted'
            : 'One or more batch permissions were denied',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text(
          'GT Permission Example',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified,
                    size: 14, color: theme.colorScheme.primary),
                const SizedBox(width: 4),
                Text(
                  'v1.2.0',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () {
              themeModeNotifier.value =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status Dashboard Card
              _buildStatusDashboard(theme),
              const SizedBox(height: 24),

              // Media & Camera Section
              _buildSectionHeader(
                theme,
                title: 'Media & Camera',
                subtitle: 'Version-aware Android 13+ & iOS 14+ media access',
                icon: Icons.perm_media_rounded,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildActionTile(
                      icon: Icons.camera_alt_rounded,
                      title: 'Request Camera',
                      subtitle: 'Capture photos and video',
                      color: Colors.deepPurple,
                      onTap: () => _handleRequest(
                        'Camera',
                        _util.requestCameraPermission,
                        permissionForDialog: Permission.camera,
                      ),
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      icon: Icons.photo_library_rounded,
                      title: 'Request Photos',
                      subtitle: 'Full or limited photo library access',
                      color: Colors.deepPurple,
                      onTap: () => _handleRequest(
                        'Photos',
                        _util.requestPhotosPermission,
                        permissionForDialog: Permission.photos,
                      ),
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      icon: Icons.add_photo_alternate_rounded,
                      title: 'Request Photos (Add Only)',
                      subtitle: 'iOS 14+ write-only photo library access',
                      color: Colors.deepPurple,
                      onTap: () => _handleRequest(
                        'Photos Add-Only',
                        _util.requestPhotosAddOnlyPermission,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Location & Network Section
              _buildSectionHeader(
                theme,
                title: 'Location & Network',
                subtitle: 'GPS, local Wi-Fi discovery, and nearby devices',
                icon: Icons.location_on_rounded,
                color: Colors.teal,
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildActionTile(
                      icon: Icons.location_on_rounded,
                      title: 'Request Location',
                      subtitle: 'When-in-use location with service check',
                      color: Colors.teal,
                      onTap: () => _handleRequest(
                        'Location',
                        _util.requestLocationPermission,
                        permissionForDialog: Permission.location,
                      ),
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      icon: Icons.lan_rounded,
                      title: 'Request Local Network',
                      subtitle: 'iOS 14+ local network device discovery',
                      color: Colors.teal,
                      onTap: () => _handleRequest(
                        'Local Network',
                        _util.requestAccessLocalNetworkPermission,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Notifications, Calendar & Alarms Section
              _buildSectionHeader(
                theme,
                title: 'Notifications, Calendar & Alarms',
                subtitle: 'Android 13+/14+ & iOS 17+ granular permissions',
                icon: Icons.notifications_active_rounded,
                color: Colors.amber.shade800,
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildActionTile(
                      icon: Icons.notifications_rounded,
                      title: 'Request Notifications',
                      subtitle: 'Push & local notification permissions',
                      color: Colors.amber.shade800,
                      onTap: () => _handleRequest(
                        'Notifications',
                        _util.requestNotificationPermission,
                        permissionForDialog: Permission.notification,
                      ),
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      icon: Icons.calendar_month_rounded,
                      title: 'Request Calendar (Full Access)',
                      subtitle: 'iOS 17+ & Android full calendar management',
                      color: Colors.amber.shade800,
                      onTap: () => _handleRequest(
                        'Calendar Full Access',
                        _util.requestCalendarFullAccessPermission,
                      ),
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      icon: Icons.alarm_rounded,
                      title: 'Request Exact Alarm',
                      subtitle: 'Android 12+/14+ exact alarm scheduling',
                      color: Colors.amber.shade800,
                      onTap: () => _handleRequest(
                        'Schedule Exact Alarm',
                        _util.requestScheduleExactAlarmPermission,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Quick Utilities
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _requestBatch,
                      icon: const Icon(Icons.checklist_rounded, size: 18),
                      label: const Text('Batch Request'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _util.openAppSettings(),
                      icon: const Icon(Icons.settings_rounded, size: 18),
                      label: const Text('Open App Settings'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusDashboard(ThemeData theme) {
    final result = _lastResult;
    Color statusColor = theme.colorScheme.primary;
    IconData statusIcon = Icons.security_rounded;
    String badgeText = 'READY';
    String messageText = 'Tap any permission below to inspect its live status.';

    if (result != null) {
      if (result.isGranted) {
        statusColor = const Color(0xFF10B981);
        statusIcon = Icons.verified_user_rounded;
        badgeText = 'GRANTED';
      } else if (result.isLimited) {
        statusColor = Colors.amber.shade800;
        statusIcon = Icons.warning_amber_rounded;
        badgeText = 'LIMITED';
      } else if (result.isPermanentlyDenied) {
        statusColor = Colors.red;
        statusIcon = Icons.block_rounded;
        badgeText = 'PERMANENTLY DENIED';
      } else {
        statusColor = Colors.orange;
        statusIcon = Icons.gpp_maybe_rounded;
        badgeText = 'DENIED';
      }
      messageText = result.message.isNotEmpty
          ? result.message
          : 'Status: ${result.status.name}';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            statusColor.withValues(alpha: 0.14),
            theme.colorScheme.primary.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: statusColor,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, size: 36, color: statusColor),
          ),
          const SizedBox(height: 12),
          Text(
            _selectedName,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            messageText,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    ThemeData theme, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }
}
