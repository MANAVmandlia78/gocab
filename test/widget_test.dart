import 'package:flutter_test/flutter_test.dart';
import 'package:gocab/main.dart';

void main() {
  testWidgets('GoCabApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const GoCabApp());

    // Verify that splash screen content renders.
    expect(find.text('Your ride, your way.'), findsOneWidget);
  });
}
