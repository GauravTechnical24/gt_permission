import 'package:flutter_test/flutter_test.dart';
import 'package:gt_permission/gt_permission.dart';

void main() {
  group('PermissionHandlerUtil', () {
    test('instance returns singleton', () {
      final instance1 = PermissionHandlerUtil.instance;
      final instance2 = PermissionHandlerUtil.instance;

      expect(instance1, same(instance2));
    });

    test('getPermissionExplanation returns non-empty string', () {
      final util = PermissionHandlerUtil.instance;
      final explanation = util.getPermissionExplanation(Permission.camera);

      expect(explanation, isNotEmpty);
      expect(explanation.toLowerCase(), contains('camera'));
    });
  });

  group('Permission enum re-export', () {
    test('Permission enum is accessible', () {
      expect(Permission.camera, isNotNull);
      expect(Permission.location, isNotNull);
      expect(Permission.storage, isNotNull);
    });

    test('PermissionStatus enum is accessible', () {
      expect(PermissionStatus.granted, isNotNull);
      expect(PermissionStatus.denied, isNotNull);
      expect(PermissionStatus.permanentlyDenied, isNotNull);
    });
  });

  group('Modern permissions & explanations', () {
    test('new permissions have dedicated explanations', () {
      final util = PermissionHandlerUtil.instance;
      const newPermissions = [
        Permission.photosAddOnly,
        Permission.calendarFullAccess,
        Permission.calendarWriteOnly,
        Permission.scheduleExactAlarm,
        Permission.sensorsAlways,
        Permission.assistant,
        Permission.backgroundRefresh,
        Permission.accessLocalNetwork,
      ];

      for (final permission in newPermissions) {
        final explanation = util.getPermissionExplanation(permission);
        expect(explanation, isNotEmpty);
        expect(
          explanation,
          isNot(
              'This permission is required for the app to function properly.'),
        );
      }
    });

    test('PermissionRequestResult helpers and toJson work correctly', () {
      final result = PermissionRequestResult(
        status: PermissionStatus.permanentlyDenied,
        isGranted: false,
        isDenied: true,
        isPermanentlyDenied: true,
        message: 'Denied permanently',
      );

      expect(result.shouldOpenSettings, isTrue);
      expect(result.canRequestAgain, isFalse);
      final json = result.toJson();
      expect(json['isGranted'], isFalse);
      expect(json['isPermanentlyDenied'], isTrue);
      expect(json['message'], 'Denied permanently');
    });
  });
}
