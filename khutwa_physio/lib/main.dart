import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import 'l10n/app_localizations.dart';
import 'router/app_router.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    pv.ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const KhutwaApp(),
    ),
  );
}

class KhutwaApp extends StatelessWidget {
  const KhutwaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context);
    return MaterialApp.router(
      title: 'Khutwa Physio',
      debugShowCheckedModeBanner: false,
      locale: app.locale,
      theme: AppTheme.forLocale(app.locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: appRouter,
    );
  }
}
