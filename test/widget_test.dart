import 'package:flutter_test/flutter_test.dart';
import 'package:book_n_go/app.dart';

void main() {
  testWidgets('App renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const BookNGoApp());
    expect(find.text('Book & Go'), findsOneWidget);
  });
}
