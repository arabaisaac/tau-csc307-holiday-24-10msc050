import 'package:flutter_test/flutter_test.dart';
import 'package:smart_unit_cgpa/main.dart';

void main() {
  testWidgets('Smart Calculator displays both calculator tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SmartCalculatorApp());

    expect(find.text('Smart Unit & CGPA Calculator'), findsOneWidget);
    expect(find.text('Unit Converter'), findsOneWidget);
    expect(find.text('CGPA Calculator'), findsOneWidget);
  });

  testWidgets('CGPA Calculator tab can be opened',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SmartCalculatorApp());

    await tester.tap(find.text('CGPA Calculator'));
    await tester.pumpAndSettle();

    expect(find.byType(CGPACalculatorScreen), findsOneWidget);
  });
}