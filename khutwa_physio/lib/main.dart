import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart' as pv;

import 'core/app_icon.dart';
import 'l10n/app_localizations.dart';
import 'router/app_router.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/khutwa_splash.dart';

void main() {
  // The fonts ship in assets/google_fonts/; don't fetch from Google at runtime.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Readex Pro'], await rootBundle.loadString('assets/google_fonts/OFL-ReadexPro.txt'));
  });
  runApp(
    pv.ChangeNotifierProvider(
      create: (_) => AppState()..bootstrap(),
      child: const KhutwaApp(),
    ),
  );
}

class KhutwaApp extends StatefulWidget {
  const KhutwaApp({super.key});

  @override
  State<KhutwaApp> createState() => _KhutwaAppState();
}

class _KhutwaAppState extends State<KhutwaApp> with WidgetsBindingObserver {
  late final GoRouter _router;
  bool _routerBuilt = false;

  /// The launch animation has finished and handed off to the app.
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // iOS only: swaps the home-screen icon for the dark variant when the
    // system is in dark mode (a no-op on Android — see core/app_icon.dart).
    // The icon itself only visibly updates once the app is backgrounded, so
    // this also re-syncs on every resume in case the system theme changed
    // while the app was away.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) syncAppIconWithBrightness(context);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) syncAppIconWithBrightness(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context);
    if (!_routerBuilt) {
      _router = buildRouter(app);
      _routerBuilt = true;
    }
    // The splash plays while the saved session loads, and holds on the
    // finished mark if loading takes longer.
    if (!_splashDone) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: app.locale,
        theme: AppTheme.forLocale(app.locale),
        darkTheme: AppTheme.forLocale(app.locale, brightness: Brightness.dark),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: KhutwaSplash(ready: !app.bootLoading, onDone: () => setState(() => _splashDone = true)),
      );
    }
    return MaterialApp.router(
      title: 'Khutwa Physio',
      debugShowCheckedModeBanner: false,
      locale: app.locale,
      theme: AppTheme.forLocale(app.locale),
      // Follows the device's light/dark setting.
      darkTheme: AppTheme.forLocale(app.locale, brightness: Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
