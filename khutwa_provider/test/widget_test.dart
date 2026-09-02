// Basic smoke test: verifies the app boots to the Today screen showing
// the therapist's name and today's schedule heading.

import 'package:flutter_test/flutter_test.dart';

import 'package:khutwa_provider/main.dart';

void main() {
  testWidgets('App boots to Today screen', (WidgetTester tester) async {
    await tester.pumpWidget(const KhutwaProviderApp());
    await tester.pumpAndSettle();

    expect(find.text('د. ليان الحداد'), findsOneWidget);
    expect(find.text('جدول اليوم'), findsOneWidget);
  });
}
