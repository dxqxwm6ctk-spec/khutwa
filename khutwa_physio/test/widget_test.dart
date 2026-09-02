// Basic smoke test: the app boots to the welcome screen without throwing.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart' as pv;

import 'package:khutwa_physio/main.dart';
import 'package:khutwa_physio/state/app_state.dart';

void main() {
  testWidgets('App boots to the welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      pv.ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const KhutwaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('خ'), findsOneWidget);
  });
}
