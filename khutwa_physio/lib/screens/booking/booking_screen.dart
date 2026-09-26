import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/address_sheet.dart';
import '../../widgets/k_ui.dart';

/// 08 Choose appointment (step 1 of 2): session type, address, a day strip,
/// the time grid, who the booking is for, optional notes, and a sticky
/// summary with Continue.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late final notesController = TextEditingController(
    text: pv.Provider.of<AppState>(context, listen: false).bookingNotes,
  );

  static const _dowAr = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _dowEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      app.loadSelectedProviderBusy();
      app.loadAddresses();
      app.loadConfig();
      app.loadFamilyMembers();
      app.loadOutstandingLateFees();
    });
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  String _dayName(int i, DateTime d, bool ar) {
    if (i == 0) return ar ? 'اليوم' : 'Today';
    return ar ? _dowAr[d.weekday - 1] : _dowEn[d.weekday - 1];
  }

  String _slotLabel(String id, bool ar) {
    final parts = id.split(':');
    return clockTime(DateTime(2000, 1, 1, int.parse(parts[0]), int.parse(parts[1])), ar);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;
    final p = app.selectedProviderDetail;
    final firstName = p == null ? '' : firstNameOf(p.name.pick(lang));
    final home = app.sessionType == SessionType.home;

    final today = DateTime.now();
    final days = [
      for (var i = 0; i < AppState.bookingDays; i++) DateTime(today.year, today.month, today.day + i),
    ];
    final selectedDay = days[app.bookingDayIndex];
    final blocker = app.bookingBlocker;
    final section = TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink);

    return Scaffold(
      appBar: KTopBar(
        title: t.bookWith(firstName),
        meta: t.stepOf(1, 2),
        onBack: () => context.pop(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
        children: [
          Text(t.sessionType, style: section),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _TypeCard(
                    icon: TablerIcons.home,
                    title: t.homeVisit,
                    meta: '${app.bookingBasePrice} ${currency(ar)} ${t.plusTransport('${app.configTransportFee}')}',
                    selected: home,
                    onTap: () => app.setSessionType(SessionType.home),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TypeCard(
                    icon: TablerIcons.video,
                    title: t.onlineSession,
                    meta: '${app.bookingBasePrice} ${currency(ar)}',
                    selected: !home,
                    onTap: () => app.setSessionType(SessionType.online),
                  ),
                ),
              ],
            ),
          ),
          if (home) ...[
            const SizedBox(height: 24),
            Text(t.addressTitle, style: section),
            const SizedBox(height: 10),
            _Group(
              children: [
                for (final a in app.addresses)
                  _RadioRow(
                    title: a.title.pick(lang),
                    meta: a.detail.pick(lang),
                    selected: app.bookingAddressId == a.id,
                    onTap: () => app.setBookingAddress(a.id),
                  ),
                InkWell(
                  onTap: () => showAddAddressSheet(context),
                  child: SizedBox(
                    height: 52,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Icon(TablerIcons.plus, size: 20, color: k.accent),
                          const SizedBox(width: 10),
                          Text(t.addNewAddress, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.accent)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (app.addresses.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(t.noAddressYet, style: TextStyle(fontSize: 13, color: k.ink2)),
              ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text(t.dayTitle, style: section)),
              Text(
                monthYear(selectedDay, ar),
                style: TextStyle(fontSize: 14, color: k.ink2),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final open = AppState.bookingSlotIds.any((s) => app.isSlotOpen(days[i], s));
                return _DayTile(
                  name: _dayName(i, days[i], ar),
                  number: '${days[i].day}',
                  selected: app.bookingDayIndex == i,
                  enabled: open,
                  onTap: () => app.setBookingDay(i),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: Text(t.timeFor('${_dayName(app.bookingDayIndex, selectedDay, ar)} ${selectedDay.day}'), style: section)),
              Text(t.sessionLength(app.bookingDurationMinutes), style: TextStyle(fontSize: 14, color: k.ink2)),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            mainAxisExtent: 44,
            children: [
              for (final id in AppState.bookingSlotIds)
                _SlotTile(
                  label: _slotLabel(id, ar),
                  open: app.isSlotOpen(app.bookingDay, id),
                  selected: app.bookingSlot == id,
                  takenLabel: t.slotTaken,
                  onTap: () => app.setBookingSlot(id),
                ),
            ],
          ),
          if (app.allowFamilyBookings && app.isLoggedIn) ...[
            const SizedBox(height: 24),
            Text(t.bookingFor, style: section),
            const SizedBox(height: 10),
            KSegmented<bool>(
              height: 44,
              expand: true,
              segments: [(false, t.forMe), (true, t.forFamily)],
              selected: app.selectedFamilyMemberId != 'self',
              onChanged: (family) {
                if (!family) {
                  app.selectFamilyMember('self');
                } else if (app.familyMembers.isNotEmpty) {
                  app.selectFamilyMember(app.familyMembers.first.id);
                } else {
                  context.push('/family');
                }
              },
            ),
            if (app.selectedFamilyMemberId != 'self') ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in app.familyMembers)
                    _MemberChip(
                      label: '${m.name.pick(lang)} · ${m.relation.pick(lang)}${ar ? '، ' : ', '}${m.age}',
                      selected: app.selectedFamilyMemberId == m.id,
                      onTap: () => app.selectFamilyMember(m.id),
                    ),
                  _MemberChip(
                    label: t.addMember,
                    icon: TablerIcons.plus,
                    dashed: true,
                    selected: false,
                    onTap: () => context.push('/family'),
                  ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 24),
          Text.rich(
            TextSpan(
              style: section,
              children: [
                TextSpan(text: '${t.notesForTherapist} '),
                TextSpan(text: t.optionalTag, style: TextStyle(fontWeight: FontWeight.w400, color: k.ink3)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: notesController,
            minLines: 3,
            maxLines: 5,
            style: TextStyle(fontSize: 16, color: k.ink, height: 1.6),
            decoration: InputDecoration(hintText: t.notesHint, hintMaxLines: 3),
            onChanged: app.setBookingNotes,
          ),
        ],
      ),
      bottomNavigationBar: KStickyBar(
        label: app.bookingSlot == null
            ? null
            : '${_dayName(app.bookingDayIndex, selectedDay, ar)} · ${_slotLabel(app.bookingSlot!, ar)}',
        value: app.bookingSlot == null ? null : (home ? t.homeVisit : t.onlineSession),
        action: FilledButton(
          onPressed: blocker == null
              ? () => context.push('/payment')
              : () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(blocker))),
          style: blocker == null
              ? null
              : FilledButton.styleFrom(backgroundColor: k.surfaceSunken, foregroundColor: k.ink3),
          child: Text(t.continueLabel),
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({required this.icon, required this.title, required this.meta, required this.selected, required this.onTap});

  final IconData icon;
  final String title;
  final String meta;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: KCard(
        selected: selected,
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: selected ? k.accent : k.ink),
                const SizedBox(width: 8),
                Flexible(child: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink))),
              ],
            ),
            const SizedBox(height: 4),
            Text(meta, style: TextStyle(fontSize: 13, color: k.ink2)),
          ],
        ),
      ),
    );
  }
}

/// Rows grouped in a `surface` card with a 1px `line` and inner dividers.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: k.surface,
        borderRadius: BorderRadius.circular(KRadius.lg),
        border: Border.all(color: k.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(color: k.line, height: 1),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({required this.title, required this.meta, required this.selected, required this.onTap});

  final String title;
  final String meta;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
                    const SizedBox(height: 2),
                    Text(meta, style: TextStyle(fontSize: 14, color: k.ink2)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              KRadioDot(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

/// A 56×72 day tile: selected is an `ink` fill; a day with no free slot has
/// `ink3` text and can't be picked.
class _DayTile extends StatelessWidget {
  const _DayTile({required this.name, required this.number, required this.selected, required this.enabled, required this.onTap});

  final String name;
  final String number;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final fg = selected ? k.bg : (enabled ? k.ink : k.ink3);
    return Semantics(
      selected: selected,
      enabled: enabled,
      button: true,
      child: Material(
        color: selected ? k.ink : k.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KRadius.md),
          side: BorderSide(color: selected ? k.ink : k.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(KRadius.md),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: TextStyle(fontSize: 12, color: selected ? k.bg : k.ink2)),
                const SizedBox(height: 2),
                Text(number, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 44px time slot. Booked slots are sunken, struck through and disabled;
/// the selected slot is `accent`.
class _SlotTile extends StatelessWidget {
  const _SlotTile({required this.label, required this.open, required this.selected, required this.takenLabel, required this.onTap});

  final String label;
  final bool open;
  final bool selected;
  final String takenLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final Color bg, fg, border;
    if (!open) {
      (bg, fg, border) = (k.surfaceSunken, k.ink3, k.surfaceSunken);
    } else if (selected) {
      (bg, fg, border) = (k.accent, k.onAccent, k.accent);
    } else {
      (bg, fg, border) = (k.surface, k.ink, k.lineStrong);
    }
    return Semantics(
      selected: selected,
      enabled: open,
      button: true,
      label: open ? label : '$label, $takenLabel',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: border)),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: open ? onTap : null,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: fg,
                decoration: open ? null : TextDecoration.lineThrough,
                decorationColor: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MemberChip extends StatelessWidget {
  const _MemberChip({required this.label, required this.selected, required this.onTap, this.icon, this.dashed = false});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: dashed ? Colors.transparent : k.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KRadius.md),
          side: BorderSide(color: selected ? k.accent : k.lineStrong, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(KRadius.md),
          onTap: onTap,
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 16, color: k.ink2), const SizedBox(width: 6)],
                Text(label, style: TextStyle(fontSize: 15, fontWeight: selected ? FontWeight.w600 : FontWeight.w400, color: dashed ? k.ink2 : k.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
