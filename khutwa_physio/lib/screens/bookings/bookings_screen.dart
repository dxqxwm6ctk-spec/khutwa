import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/booking.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/pill_chip.dart';
import '../../widgets/reschedule_sheet.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  BookingTab tab = BookingTab.upcoming;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pv.Provider.of<AppState>(context, listen: false).loadBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final list = tab == BookingTab.upcoming ? app.upcomingBookings : app.pastBookings;

    return Scaffold(
      appBar: AppBar(title: Text(t.navBookings)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                Expanded(child: PillChip(label: t.upcoming, selected: tab == BookingTab.upcoming, onTap: () => setState(() => tab = BookingTab.upcoming))),
                const SizedBox(width: 8),
                Expanded(child: PillChip(label: t.past, selected: tab == BookingTab.past, onTap: () => setState(() => tab = BookingTab.past))),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(child: Text(t.noBookingsYet, style: const TextStyle(color: KColors.muted)))
                : ListView.separated(
                    padding: const EdgeInsets.all(22),
                    itemCount: list.length,
                    separatorBuilder: (context, i) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _BookingCard(booking: list[i], lang: lang, t: t, app: app),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.lang, required this.t, required this.app});

  final Booking booking;
  final String lang;
  final AppLocalizations t;
  final AppState app;

  (Color, Color, String) _statusStyle() {
    switch (booking.status) {
      case BookingStatus.confirmed:
        return (KColors.tealTint, KColors.teal, lang == 'ar' ? 'مؤكد' : 'Confirmed');
      case BookingStatus.pending:
        return (KColors.orangeTint, KColors.orange, lang == 'ar' ? 'بانتظار التأكيد' : 'Pending');
      case BookingStatus.done:
        return (KColors.successTint, KColors.success, lang == 'ar' ? 'مكتملة' : 'Completed');
      case BookingStatus.cancelled:
        return (KColors.errorTint, KColors.error, lang == 'ar' ? 'ملغاة' : 'Cancelled');
    }
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final ar = app.isArabic;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ar ? 'إلغاء الحجز؟' : 'Cancel this booking?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ar ? 'تراجع' : 'Keep it')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ar ? 'إلغاء الحجز' : 'Cancel booking', style: const TextStyle(color: KColors.error)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (await app.cancelAppointment(booking.id) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.toastCancelled)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (tagBg, tagFg, statusLabel) = _statusStyle();

    String primaryLabel;
    String secondaryLabel;
    VoidCallback primaryAction;
    VoidCallback secondaryAction;

    switch (booking.status) {
      case BookingStatus.confirmed:
        primaryLabel = t.track;
        secondaryLabel = t.reschedule;
        primaryAction = () {
          app.openTracking(booking.id, booking.providerId);
          context.push('/track');
        };
        secondaryAction = () => showRescheduleSheet(
              context,
              appointmentId: booking.id,
              therapistId: booking.providerId,
              durationMinutes: booking.durationMinutes,
              current: booking.scheduledAt,
            );
      case BookingStatus.pending:
        primaryLabel = t.chat;
        secondaryLabel = t.cancel;
        primaryAction = () {
          app.selectProvider(booking.providerId);
          context.push('/chat');
        };
        secondaryAction = () => _confirmCancel(context);
      case BookingStatus.done:
        primaryLabel = t.rateSession;
        secondaryLabel = t.bookAgain;
        primaryAction = () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => _ReviewSheet(appointmentId: booking.id),
            );
        secondaryAction = () {
          app.selectProvider(booking.providerId);
          context.push('/physio/${booking.providerId}');
        };
      case BookingStatus.cancelled:
        primaryLabel = t.bookAgain;
        secondaryLabel = t.receipt;
        primaryAction = () {
          app.selectProvider(booking.providerId);
          context.push('/physio/${booking.providerId}');
        };
        secondaryAction = () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(lang == 'ar' ? 'ما في مبلغ مستحق' : 'Nothing is owed')),
            );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.cardBorder)),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: KColors.tealTint,
                child: Text(booking.providerInitials.pick(lang), style: const TextStyle(color: KColors.teal, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.providerName.pick(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(booking.detail.pick(lang), style: const TextStyle(fontSize: 12.5, color: KColors.muted)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(99)),
                child: Text(statusLabel, style: TextStyle(color: tagFg, fontSize: 11.5, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 42)),
                  onPressed: primaryAction,
                  child: Text(primaryLabel, style: const TextStyle(fontSize: 13.5)),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                  onPressed: secondaryAction,
                  child: Text(secondaryLabel, style: const TextStyle(fontSize: 13.5)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.appointmentId});

  final String appointmentId;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int rating = 5;
  final commentController = TextEditingController();

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
        decoration: const BoxDecoration(color: KColors.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.rateThisSession, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(t.yourRating, style: const TextStyle(fontSize: 13.5, color: KColors.muted)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final filled = rating >= i + 1;
                return IconButton(
                  onPressed: () => setState(() => rating = i + 1),
                  icon: Icon(filled ? Icons.star_rounded : Icons.star_border_rounded, color: KColors.gold, size: 34),
                );
              }),
            ),
            TextField(
              controller: commentController,
              maxLines: 3,
              decoration: InputDecoration(hintText: t.addComment),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final app = pv.Provider.of<AppState>(context, listen: false);
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                final ok = await app.submitReview(
                  widget.appointmentId,
                  stars: rating,
                  text: commentController.text.trim(),
                );
                if (!mounted) return;
                navigator.pop();
                messenger.showSnackBar(SnackBar(content: Text(ok ? t.submit : app.toast ?? t.submit)));
              },
              child: Text(t.submit),
            ),
          ],
        ),
      ),
    );
  }
}
