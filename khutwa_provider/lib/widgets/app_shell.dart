import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/toast_overlay.dart';

/// Wraps the four tab screens (today/schedule/earnings/me) with the bottom
/// navigation bar, mirroring the design's `tabs`/`showTabs` logic.
class AppShell extends StatelessWidget {
  final Widget child;
  final int currentIndex;
  final AppState appState;
  final Strings strings;

  const AppShell({
    super.key,
    required this.child,
    required this.currentIndex,
    required this.appState,
    required this.strings,
  });

  static const _routes = ['/today', '/schedule', '/earnings', '/me'];
  static const _icons = [
    Icons.watch_later_outlined,
    Icons.calendar_month_outlined,
    Icons.bar_chart_rounded,
    Icons.person_outline,
  ];

  @override
  Widget build(BuildContext context) {
    final labels = [strings.tabToday, strings.tabSchedule, strings.tabEarnings, strings.tabMe];
    return Scaffold(
      body: Stack(
        children: [
          child,
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ToastOverlay(message: appState.toast),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.cardBorder)),
          ),
          child: Row(
            children: List.generate(4, (i) {
              final on = i == currentIndex;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    if (i != currentIndex) {
                      context.go(_routes[i]);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Icon(_icons[i], size: 22, color: on ? AppColors.teal : const Color(0xFFA3B0AD)),
                        const SizedBox(height: 5),
                        Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                            color: on ? AppColors.teal : const Color(0xFFA3B0AD),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
