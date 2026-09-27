import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/notification.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

IconData notificationIcon(NotificationKind kind) => switch (kind) {
      NotificationKind.reminder => TablerIcons.alarm,
      NotificationKind.message => TablerIcons.message_circle,
      NotificationKind.review => TablerIcons.star,
      NotificationKind.promo => TablerIcons.receipt,
      NotificationKind.request => TablerIcons.calendar_plus,
      NotificationKind.payout => TablerIcons.wallet,
      NotificationKind.license => TablerIcons.certificate,
    };

/// 19 / 27 Notifications (both roles), grouped by day. Unread rows sit on `surface` with a
/// 600-weight title and a clay dot; read rows are transparent at 500.
/// "Mark all as read" in the top bar; 19b is the empty state.
class NotifsScreen extends StatefulWidget {
  const NotifsScreen({super.key});

  @override
  State<NotifsScreen> createState() => _NotifsScreenState();
}

class _NotifsScreenState extends State<NotifsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (app.isLoggedIn) app.loadNotifications();
    });
  }

  String _dayLabel(DateTime? d, AppLocalizations t, bool ar) {
    if (d == null) return '';
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day).difference(DateTime(d.year, d.month, d.day)).inDays;
    return switch (diff) {
      0 => t.today,
      1 => t.yesterday,
      _ => dayMonth(d, ar),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = app.isArabic;
    final items = app.notifications;
    final anyUnread = items.any((n) => !n.isRead);

    final rows = <Widget>[];
    String? lastDay;
    for (final n in items) {
      final day = _dayLabel(n.createdAt, t, ar);
      if (day != lastDay) {
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 16, KSpace.screen, 8),
          child: Text(day, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: k.ink2)),
        ));
        lastDay = day;
      }
      rows.add(_Row(n: n, lang: app.lang, onTap: () => app.markNotificationRead(n.id)));
    }

    return Scaffold(
      appBar: KTopBar(
        title: t.notificationsTitle,
        onBack: () => context.canPop() ? context.pop() : context.go(app.isTherapist ? '/provider/today' : '/home'),
        actions: [
          if (anyUnread)
            TextButton(
              onPressed: app.markAllNotificationsRead,
              child: Text(t.markAllRead, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            ),
        ],
      ),
      body: items.isEmpty && app.notificationsLoading
          ? ListView(
              padding: const EdgeInsets.all(KSpace.screen),
              children: [for (var i = 0; i < 4; i++) const Padding(padding: EdgeInsets.only(bottom: 12), child: KSkeleton(height: 72))],
            )
          : items.isEmpty
              ? ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 80),
                      child: KEmptyState(icon: TablerIcons.bell, title: t.noNotificationsTitle, body: t.noNotificationsBody),
                    ),
                  ],
                )
              : RefreshIndicator(
                  onRefresh: app.loadNotifications,
                  child: ListView(padding: const EdgeInsets.only(bottom: 24), children: rows),
                ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.n, required this.lang, required this.onTap});

  final AppNotification n;
  final String lang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final unread = !n.isRead;
    return Material(
      color: unread ? k.surface : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: KSpace.screen, vertical: 14),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: k.line))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: k.surface,
                  borderRadius: BorderRadius.circular(KRadius.md),
                  border: Border.all(color: k.line),
                ),
                child: Icon(notificationIcon(n.kind), size: 20, color: k.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(n.title.pick(lang), style: TextStyle(fontSize: 16, fontWeight: unread ? FontWeight.w600 : FontWeight.w500, color: k.ink)),
                    if (n.body.pick(lang).isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(n.body.pick(lang), style: TextStyle(fontSize: 14, color: k.ink2, height: 1.5)),
                    ],
                    const SizedBox(height: 4),
                    Text(n.time.pick(lang), style: TextStyle(fontSize: 13, color: k.ink3)),
                  ],
                ),
              ),
              if (unread)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8, top: 6),
                  child: Container(width: 8, height: 8, decoration: BoxDecoration(color: k.clay, shape: BoxShape.circle)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
