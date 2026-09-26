import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/booking_sheets.dart';
import '../../widgets/k_ui.dart';

/// 14 My bookings: upcoming and past tabs (underline), booking cards with
/// the status chip, reference, therapist, time, type and patient, amount,
/// and two actions that depend on the status. 14c covers the empty, error
/// and loading states.
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (!app.isLoggedIn) return;
      app.loadBookings();
      app.loadFamilyMembers();
      app.loadConfig();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final upcoming = app.upcomingBookings.length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(KSpace.screen, 16, KSpace.screen, 8),
              child: Text(t.navBookings, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 28)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: KSpace.screen),
              child: TabBar(
                controller: _tabs,
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorWeight: 2,
                tabs: [
                  Tab(text: upcoming > 0 ? '${t.tabUpcoming} · $upcoming' : t.tabUpcoming),
                  Tab(text: t.tabPast),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _BookingList(bookings: app.upcomingBookings, past: false),
                  _BookingList(bookings: app.pastBookings, past: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({required this.bookings, required this.past});

  final List<Booking> bookings;
  final bool past;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);

    if (bookings.isEmpty && app.bookingsLoading) {
      return ListView(
        padding: const EdgeInsets.all(KSpace.screen),
        children: [for (var i = 0; i < 2; i++) const Padding(padding: EdgeInsets.only(bottom: 12), child: KSkeleton(height: 160))],
      );
    }
    if (bookings.isEmpty && app.bookingsError) {
      return ListView(
        padding: const EdgeInsets.all(KSpace.screen),
        children: [KErrorBlock(title: t.bookingsErrorTitle, body: t.bookingsErrorBody, onRetry: app.loadBookings)],
      );
    }
    if (bookings.isEmpty) {
      return ListView(
        children: [
          KEmptyState(
            icon: past ? TablerIcons.history : TablerIcons.calendar,
            title: past ? t.noPastTitle : t.noBookingsTitle,
            body: past ? t.noPastBody : t.noBookingsBody,
            actionLabel: past ? null : t.findTherapist,
            onAction: () => context.go('/search'),
          ),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: app.loadBookings,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 16, KSpace.screen, 24),
        itemCount: bookings.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _BookingCard(booking: bookings[i]),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context, listen: false);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;
    final b = booking;
    final name = b.providerName.pick(lang);
    final member = b.familyMemberId == null ? null : app.familyMembers.where((m) => m.id == b.familyMemberId).firstOrNull;
    final at = b.scheduledAt;
    final lateFee = b.stage == VisitStage.cancelled && b.lateCancelFee > 0;

    void track() {
      app.openTracking(b.id, b.providerId);
      context.push('/track');
    }

    void chat() {
      app.selectProvider(b.providerId);
      context.push('/chat');
    }

    void bookAgain() {
      app.selectProvider(b.providerId);
      context.push('/physio/${b.providerId}');
    }

    void reschedule() => showRescheduleSheet(
          context,
          appointmentId: b.id,
          therapistId: b.providerId,
          durationMinutes: b.durationMinutes,
          current: at,
          otherName: name,
        );

    final secondaryStyle = OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44));
    final destructiveStyle = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(44),
      foregroundColor: k.error,
      side: BorderSide(color: k.errorLine),
    );
    final tintedStyle = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(44),
      backgroundColor: k.accentSoft,
      foregroundColor: k.accentStrong,
    );
    final primaryStyle = FilledButton.styleFrom(minimumSize: const Size.fromHeight(44));

    final List<Widget> actions = switch (b.stage) {
      VisitStage.pending => [
          Expanded(child: FilledButton.icon(style: tintedStyle, onPressed: chat, icon: const Icon(TablerIcons.message_circle, size: 18), label: Text(t.chat))),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton(
              style: destructiveStyle,
              onPressed: () => showCancelDialog(context, appointmentId: b.id, status: 'PENDING', scheduledAt: at),
              child: Text(t.cancel),
            ),
          ),
        ],
      VisitStage.confirmed || VisitStage.onTheWay || VisitStage.arrived || VisitStage.inSession => [
          Expanded(child: FilledButton.icon(style: primaryStyle, onPressed: track, icon: const Icon(TablerIcons.map_pin, size: 18), label: Text(t.track))),
          if (b.stage == VisitStage.confirmed) ...[
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton(style: secondaryStyle, onPressed: reschedule, child: Text(t.reschedule))),
          ],
        ],
      VisitStage.completed => [],
      _ => [Expanded(child: OutlinedButton(style: secondaryStyle, onPressed: bookAgain, child: Text(t.bookAgain)))],
    };

    return KCard(
      onTap: track,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              KStatusChip(stage: b.stage, label: lateFee ? t.cancelledWithFee(money(b.lateCancelFee)) : null),
              const Spacer(),
              Text(bookingRef(b.id), style: TextStyle(fontSize: 13, color: k.ink3, letterSpacing: .5)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              KAvatar(initials: b.providerInitials.pick(lang)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                    if (at != null) Text('${relativeDay(at, ar)} · ${clockTime(at, ar)}', style: TextStyle(fontSize: 14, color: k.ink2)),
                    Text(
                      lateFee
                          ? t.feeAddedNext
                          : [b.isHome ? t.homeVisit : t.onlineSession, if (member != null) member.name.pick(lang)].join(' · '),
                      style: TextStyle(fontSize: 13, color: k.ink2),
                    ),
                  ],
                ),
              ),
              if (!lateFee && b.stage != VisitStage.cancelled && b.stage != VisitStage.declined)
                Text(money(b.total), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
            ],
          ),
          if (b.stage == VisitStage.completed) ...[
            const SizedBox(height: 14),
            if (!b.reviewed) ...[
              FilledButton.icon(
                style: primaryStyle,
                onPressed: () async {
                  if (await showRateSheet(context, appointmentId: b.id, therapistName: name)) app.loadBookings();
                },
                icon: const Icon(TablerIcons.star, size: 18),
                label: Text(t.rateSession),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(child: OutlinedButton(style: secondaryStyle, onPressed: bookAgain, child: Text(t.bookAgain))),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: secondaryStyle,
                    onPressed: () => showReceiptSheet(context, b.raw),
                    icon: const Icon(TablerIcons.receipt, size: 18),
                    label: Text(t.receipt),
                  ),
                ),
              ],
            ),
          ] else if (actions.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(children: actions),
          ],
        ],
      ),
    );
  }
}
