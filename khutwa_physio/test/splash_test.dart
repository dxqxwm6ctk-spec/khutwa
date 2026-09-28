import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:khutwa_physio/widgets/khutwa_splash.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  Widget host({required bool ready, required VoidCallback onDone}) =>
      MaterialApp(home: KhutwaSplash(ready: ready, onDone: onDone));

  testWidgets('holds on the finished mark until ready, then exits', (tester) async {
    var done = 0;
    await tester.pumpWidget(host(ready: false, onDone: () => done++));
    // Build + wordmark take 2.5 s; with loading still going it waits.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    expect(done, 0);
    expect(find.text('خِطوة'), findsOneWidget);
    expect(find.text('KHUTWA'), findsOneWidget);

    await tester.pumpWidget(host(ready: true, onDone: () => done++));
    await tester.pumpAndSettle();
    expect(done, 1);
  });

  testWidgets('plays straight through when the app is already loaded', (tester) async {
    var done = 0;
    await tester.pumpWidget(host(ready: true, onDone: () => done++));
    await tester.pump(const Duration(milliseconds: 2000));
    expect(done, 0);
    await tester.pumpAndSettle();
    expect(done, 1);
  });
}
