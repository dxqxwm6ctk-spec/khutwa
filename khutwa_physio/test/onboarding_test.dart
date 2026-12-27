import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart' as pv;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:khutwa_physio/l10n/app_localizations.dart';
import 'package:khutwa_physio/screens/auth/auth_screen.dart';
import 'package:khutwa_physio/state/app_state.dart';
import 'package:khutwa_physio/theme/app_theme.dart';

Widget _host(Widget child, {Locale locale = const Locale('en')}) => pv.ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        locale: locale,
        theme: AppTheme.forLocale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

/// The sign-in choice (Apple, Google or phone) comes first; pick phone.
Future<void> _openPhoneStep(WidgetTester tester) async {
  await tester.pumpWidget(_host(const AuthScreen(roleHint: UserRole.patient)));
  await tester.tap(find.text('Continue with phone number'));
  await tester.pump();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('phone field drops the leading zero and groups the digits', (tester) async {
    await _openPhoneStep(tester);
    await tester.enterText(find.byType(TextField), '0795550142');
    await tester.pump();
    expect(find.text('79 555 0142'), findsOneWidget);
  });

  testWidgets('a number that does not start with 7 is rejected inline', (tester) async {
    await _openPhoneStep(tester);
    await tester.enterText(find.byType(TextField), '612345678');
    await tester.tap(find.text('Send code'));
    await tester.pump();
    expect(find.text('Enter a 9-digit Jordanian mobile number starting with 7.'), findsOneWidget);
  });
}
