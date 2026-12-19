import 'package:flutter_test/flutter_test.dart';
import 'package:propertywala_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PropertywalaApp());

    // Verify app renders successfully without throwing errors
    expect(find.byType(PropertywalaApp), findsOneWidget);
  });
}
