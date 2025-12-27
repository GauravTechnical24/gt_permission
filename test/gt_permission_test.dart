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
}
