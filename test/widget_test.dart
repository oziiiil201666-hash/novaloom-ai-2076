import 'package:flutter_test/flutter_test.dart';
import 'package:novaloom_ai/main.dart';

void main() {
  testWidgets('NovaLoomApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NovaLoomApp());
    expect(find.byType(NovaLoomApp), findsOneWidget);
  });
}
