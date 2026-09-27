// Smoke test: with no stored session the app finishes booting and lands on
// the welcome screen.

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart' as pv;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:khutwa_physio/main.dart';
import 'package:khutwa_physio/screens/welcome/welcome_screen.dart';
import 'package:khutwa_physio/state/app_state.dart';
import 'package:khutwa_physio/widgets/k_ui.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Tests have no network; fall back to the platform font.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('App boots to the welcome screen', (WidgetTester tester) async {
    final app = AppState();
    await tester.runAsync(app.bootstrap);
    await tester.pumpWidget(
      pv.ChangeNotifierProvider.value(value: app, child: const KhutwaApp()),
    );
    await tester.pumpAndSettle();

    expect(app.bootLoading, isFalse);
    expect(app.isLoggedIn, isFalse);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(KLogo), findsOneWidget);
  });
}
