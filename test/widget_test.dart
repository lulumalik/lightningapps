import 'package:flutter_test/flutter_test.dart';
import 'package:lightningapps/main.dart';

void main() {
  testWidgets('Lightning App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LightningApp());

    // Verify that the app title is displayed
    expect(find.text('Lightning Prediction System'), findsOneWidget);
  });
}
