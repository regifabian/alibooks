import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alibooks/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AliBooksApp());
    expect(find.byType(AliBooksApp), findsOneWidget);

    // Tutup app lalu habiskan timer animasi splash, supaya tidak tersisa
    // saat test selesai.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
