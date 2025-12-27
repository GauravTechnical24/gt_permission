import 'package:flutter_test/flutter_test.dart';
import 'package:gt_permission_example/main.dart';

void main() {
  testWidgets('PermissionExampleScreen displays correctly', (
    WidgetTester tester,
  ) async {
    // Build the app
    await tester.pumpWidget(const MyApp());

    // Verify that the app title is displayed
    expect(find.text('GT Permission Example'), findsOneWidget);

    // Verify permission buttons are present
    expect(find.text('Request Camera'), findsOneWidget);
    expect(find.text('Request Location'), findsOneWidget);
    expect(find.text('Request Notifications'), findsOneWidget);
    expect(find.text('Request Photos'), findsOneWidget);

    // Verify settings button is present
    expect(find.text('Open App Settings'), findsOneWidget);
  });
}
