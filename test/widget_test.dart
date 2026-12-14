import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/main.dart';

void main() {
  testWidgets('app renders the scaffold', (tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('Hello World!'), findsOneWidget);
  });
}
