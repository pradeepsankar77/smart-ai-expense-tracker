import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('Smart Expense Tracker app test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartExpenseTrackerApp());
    expect(find.byType(SmartExpenseTrackerApp), findsOneWidget);
  });
}
