import 'package:dramabal_mobile/src/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('portal page renders', (WidgetTester tester) async {
    await tester.pumpWidget(const DramabalApp());

    expect(find.text('Movie Portal Selection'), findsOneWidget);
    expect(find.text('Total Items'), findsNothing);
  });
}
