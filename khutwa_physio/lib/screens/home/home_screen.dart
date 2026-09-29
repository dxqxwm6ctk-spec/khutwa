import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../models/booking.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';
import '../../widgets/specialties.dart';

/// 04 Home: greeting and bell, a search field, the upcoming-session card,
/// the specialty grid and the top-rated therapists. Guests see "Guest" and
/// no upcoming card.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      app.loadProviders();
      if (app.isLoggedIn) {
        app.loadBookings();
        app.loadNotifications();
      }
    });
  }

  void _openSearch(String category) {
    pv.Provider.of<AppState>(context, listen: false).openSearchFor(category);
    context.go('/search');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;
    final topRated = (List.of(app.providers)..sort((a, b) => b.rating.compareTo(a.rating))).take(3).toList();
    final nextBooking = app.isLoggedIn && app.upcomingBookings.isNotEmpty ? app.upcomingBookings.first : null;
    final name = app.isLoggedIn && !app.hasDefaultName ? app.userName! : t.guest;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([app.loadProviders(), if (app.isLoggedIn) app.loadBookings()]);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateTime.now().hour < 12 ? t.greetingMorning : t.greetingEvening,
                          style: TextStyle(fontSize: 14, color: k.ink2),
                        ),
                        const SizedBox(height: 2),
                        Text(name, style: Theme.of(context).textTheme.headlineSmall),
                      ],
                    ),
                  ),
                  KIconButton(
                    icon: TablerIcons.bell,
                    tooltip: t.notifications,
                    round: true,
                    badge: app.unreadNotificationCount > 0,
                    onPressed: () => context.push('/notifs'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SearchField(hint: t.searchHint, onTap: () => context.go('/search')),
              if (nextBooking != null) ...[
                const SizedBox(height: 20),
                _UpcomingCard(booking: nextBooking, ar: ar, lang: lang),
              ],
              const SizedBox(height: 24),
              Text(t.quickSpecialtiesTitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink)),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.45,
                children: [
                  for (final s in kSpecialties.where((s) => s.$1 != kCupping))
                    _SpecialtyTile(icon: s.$3, label: s.$2.pick(lang), onTap: () => _openSearch(s.$1)),
                  _SpecialtyTile(icon: TablerIcons.category, label: t.allSpecialties, onTap: () => _openSearch('all')),
                ],
              ),
              // Dry cupping sits apart from the physiotherapy specialties: a
              // different, unlicensed service, labelled as such up front.
              const SizedBox(height: 8),
              Material(
                color: k.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: k.line)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openSearch(kCupping),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(TablerIcons.circles, size: 22, color: k.accent),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ar ? 'حجامة جافة' : 'Dry cupping', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.ink)),
                              Text(
                                ar ? 'بدون جروح · غير مرخّصة من وزارة الصحة' : 'No cuts · not licensed by the Ministry of Health',
                                style: TextStyle(fontSize: 12, color: k.warning),
                              ),
                            ],
                          ),
                        ),
                        Icon(ar ? TablerIcons.chevron_left : TablerIcons.chevron_right, size: 18, color: k.ink3),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              KSectionHeader(title: t.topRated, action: t.seeAll, onAction: () => _openSearch('all')),
              if (topRated.isEmpty && app.providersLoading)
                for (var i = 0; i < 3; i++) const KTherapistRowSkeleton()
              else if (topRated.isEmpty && app.providersError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: KErrorBlock(
                    title: ar ? 'تعذّر تحميل المعالجين' : "Couldn't load therapists",
                    body: ar ? 'تحقّق من اتصالك ثم حاول مرة أخرى.' : 'Check your connection and try again.',
                    onRetry: app.loadProviders,
                  ),
                )
              else if (topRated.isEmpty)
                KEmptyState(icon: TablerIcons.stethoscope, title: t.noTherapistsYet, body: t.noTherapistsYetBody)
              else
                for (final p in topRated)
                  KTherapistRow(
                    initials: p.initials.pick(lang),
                    photoUrl: p.photoUrl,
                    unlicensed: !p.mohLicensed,
                    student: p.isStudent,
                    name: p.name.pick(lang),
                    specialty: p.spec.pick(lang),
                    rating: p.rating.toStringAsFixed(1),
                    price: localizeNumber(p.price, lang),
                    distance: app.distanceTo(p) == null ? null : '${app.distanceTo(p)!.toStringAsFixed(1)} ${ar ? 'كم' : 'km'}',
                    nextAvailable: p.next.pick(lang),
                    inlineSpecialty: true,
                    onTap: () {
                      app.selectProvider(p.id);
                      context.push('/physio/${p.id}');
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      button: true,
      label: hint,
      child: Material(
        color: k.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KRadius.md), side: BorderSide(color: k.lineStrong)),
        child: InkWell(
          borderRadius: BorderRadius.circular(KRadius.md),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(TablerIcons.search, size: 22, color: k.ink3),
                  const SizedBox(width: 10),
                  Expanded(child: Text(hint, style: TextStyle(fontSize: 16, color: k.ink3), overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.booking, required this.ar, required this.lang});

  final Booking booking;
  final bool ar;
  final String lang;

  String _when() {
    final at = booking.scheduledAt;
    final type = booking.isHome ? (ar ? 'زيارة منزلية' : 'Home visit') : (ar ? 'جلسة عبر الإنترنت' : 'Online session');
    if (at == null) return type;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dayDiff = DateTime(at.year, at.month, at.day).difference(today).inDays;
    final day = switch (dayDiff) {
      0 => ar ? 'اليوم' : 'Today',
      1 => ar ? 'غداً' : 'Tomorrow',
      _ => '${at.day}/${at.month}',
    };
    final h = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final time = '$h:${at.minute.toString().padLeft(2, '0')} ${at.hour < 12 ? (ar ? 'ص' : 'AM') : (ar ? 'م' : 'PM')}';
    return '$day · $time · $type';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final app = pv.Provider.of<AppState>(context, listen: false);
    return KCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(t.upcomingSession, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: k.ink2))),
              KStatusChip(stage: booking.stage),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              KAvatar(initials: booking.providerInitials.pick(lang), mine: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.providerName.pick(lang), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                    const SizedBox(height: 2),
                    Text(_when(), style: TextStyle(fontSize: 14, color: k.ink2)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () {
                    app.openTracking(booking.id, booking.providerId);
                    context.push('/track');
                  },
                  child: Text(t.trackSession),
                ),
              ),
              const SizedBox(width: 10),
              KIconButton(
                icon: TablerIcons.message_circle,
                tooltip: t.chat,
                size: 48,
                borderColor: k.lineStrong,
                onPressed: () {
                  app.selectProvider(booking.providerId);
                  context.push('/chat');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpecialtyTile extends StatelessWidget {
  const _SpecialtyTile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Material(
      color: k.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KRadius.md), side: BorderSide(color: k.line)),
      child: InkWell(
        borderRadius: BorderRadius.circular(KRadius.md),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: k.accent),
            const SizedBox(height: 6),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: k.ink)),
          ],
        ),
      ),
    );
  }
}
