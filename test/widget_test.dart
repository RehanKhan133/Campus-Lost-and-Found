import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/main.dart';

void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    await tester.pumpWidget(const DhamtorfinderApp());
    expect(find.text('DHAMTOR FINDER'), findsOneWidget);
  });
}