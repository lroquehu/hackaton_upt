import 'package:flutter_test/flutter_test.dart';
import 'package:hackaton/main.dart';

void main() {
  testWidgets('Tourist Guide App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TouristGuideApp());

    // Verify that our app starts with the title.
    expect(find.text('Guía Turística'), findsWidgets);
    
    // Verify that we have some popular places text
    expect(find.text('Explora el Mundo'), findsOneWidget);
  });
}
