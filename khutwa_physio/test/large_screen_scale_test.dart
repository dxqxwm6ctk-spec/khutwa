import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khutwa_physio/widgets/large_screen_scale.dart';

void main() {
  Future<Size> layoutAt(WidgetTester tester, Size screen, {VoidCallback? onTap}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
    late Size seen;
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => LargeScreenScale(child: child!),
      home: Builder(builder: (context) {
        seen = MediaQuery.sizeOf(context);
        return Scaffold(body: Align(alignment: Alignment.bottomRight, child: TextButton(onPressed: onTap, child: const Text('Go'))));
      }),
    ));
    return seen;
  }

  testWidgets('leaves phones and foldables alone', (tester) async {
    expect(await layoutAt(tester, const Size(440, 956)), const Size(440, 956));
    expect(await layoutAt(tester, const Size(669, 951)), const Size(669, 951));
  });

  testWidgets('enlarges the interface on an iPad and keeps taps working', (tester) async {
    var taps = 0;
    final size = await layoutAt(tester, const Size(1032, 1376), onTap: () => taps++);
    expect(size.width, closeTo(680, .01));
    expect(size.height, closeTo(1376 * 680 / 1032, .01));
    expect(tester.getBottomRight(find.byType(Scaffold)).dx, closeTo(1032, .01));
    await tester.tap(find.text('Go'));
    expect(taps, 1);
  });
}
