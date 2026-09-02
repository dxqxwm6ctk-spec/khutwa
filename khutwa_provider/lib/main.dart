import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const KhutwaProviderApp());
}

class KhutwaProviderApp extends StatefulWidget {
  const KhutwaProviderApp({super.key});

  @override
  State<KhutwaProviderApp> createState() => _KhutwaProviderAppState();
}

class _KhutwaProviderAppState extends State<KhutwaProviderApp> {
  final AppState _appState = AppState();
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = buildRouter(_appState);
    _appState.addListener(_onStateChanged);
  }

  void _onStateChanged() => setState(() {});

  @override
  void dispose() {
    _appState.removeListener(_onStateChanged);
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arabic = _appState.arabic;
    return MaterialApp.router(
      title: 'Khutwa Provider',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(arabic: arabic),
      routerConfig: _router,
      locale: Locale(arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
