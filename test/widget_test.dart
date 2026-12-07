import 'package:flutter_test/flutter_test.dart';

import 'package:alibooks/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AliBooksApp());
    expect(find.byType(AliBooksApp), findsOneWidget);
  });
}
