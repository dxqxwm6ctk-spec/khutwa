import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import 'l10n/app_localizations.dart';
import 'router/app_router.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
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

class _KhutwaAppState extends State<KhutwaApp> {
  late final GoRouter _router;
  bool _routerBuilt = false;

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context);
    if (!_routerBuilt) {
      _router = buildRouter(app);
      _routerBuilt = true;
    }
    if (app.bootLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: app.locale,
        theme: AppTheme.forLocale(app.locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return MaterialApp.router(
      title: 'Khutwa Physio',
      debugShowCheckedModeBanner: false,
      locale: app.locale,
      theme: AppTheme.forLocale(app.locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
