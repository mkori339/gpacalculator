import 'package:daywork/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows splash screen then loads the redesigned GPA dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('GPA Calculator'), findsOneWidget);
    expect(find.text('Powered by mkori'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 5200));
    await tester.pumpAndSettle();

    expect(find.text('No courses yet'), findsOneWidget);
    expect(find.text('0.00'), findsOneWidget);
    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('Credits'), findsOneWidget);
  });
}
