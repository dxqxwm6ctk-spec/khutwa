import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/sticky_bottom_bar.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final notesController = TextEditingController();

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final ar = lang == 'ar';

    final openSlots = app.bookingDayIndex == 0 ? MockData.openSlotsToday : MockData.openSlotsOtherDays;

    return Scaffold(
      appBar: AppBar(title: Text(t.bookSession)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(t.sessionType, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _OptionCard(
                        title: t.homeVisit,
                        meta: ar ? '٦٠ دقيقة — الأخصائي يجيك' : '60 min — therapist comes to you',
                        selected: app.sessionType == SessionType.home,
                        onTap: () => app.setSessionType(SessionType.home),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _OptionCard(
                        title: t.onlineSession,
                        meta: ar ? '٣٠ دقيقة' : '30 min',
                        selected: app.sessionType == SessionType.online,
                        onTap: () => app.setSessionType(SessionType.online),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(t.chooseDay, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 70,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: MockData.dayNumbers.length,
                    separatorBuilder: (context, i) => const SizedBox(width: 9),
                    itemBuilder: (context, i) {
                      final selected = app.bookingDayIndex == i;
                      return GestureDetector(
                        onTap: () => app.setBookingDay(i),
                        child: Container(
                          width: 62,
                          decoration: BoxDecoration(
                            color: selected ? KColors.tealTint : Colors.white,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(color: selected ? KColors.teal : KColors.cardBorder, width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(ar ? MockData.dayLabelsAr[i] : MockData.dayLabelsEn[i],
                                  style: TextStyle(fontSize: 11.5, color: selected ? KColors.teal : KColors.muted)),
                              const SizedBox(height: 4),
                              Text('${MockData.dayNumbers[i]}',
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w700, color: selected ? KColors.teal : KColors.ink)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Text(t.chooseTime, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 9,
                  crossAxisSpacing: 9,
                  childAspectRatio: 2.1,
                  children: MockData.allSlotIds.map((id) {
                    final open = openSlots.contains(id);
                    final selected = app.bookingSlot == id;
                    final label = MockData.slotLabels[id]![ar ? 0 : 1];
                    return GestureDetector(
                      onTap: open
                          ? () => app.setBookingSlot(id)
                          : () => ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(ar ? 'هذا الموعد محجوز' : 'That slot is taken')),
                              ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: !open ? KColors.surfaceMuted : (selected ? KColors.teal : Colors.white),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: !open ? KColors.surfaceMuted : (selected ? KColors.teal : KColors.cardBorder), width: 1.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                            color: !open ? KColors.dashedBorder : (selected ? Colors.white : KColors.ink),
                            decoration: !open ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Text(t.deliveryAddress, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                for (final a in MockData.addresses) ...[
                  _OptionCard(
                    title: a.title.pick(lang),
                    meta: a.detail.pick(lang),
                    selected: app.bookingAddressId == a.id,
                    onTap: () => app.setBookingAddress(a.id),
                    alignStart: true,
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 12),
                Text(t.addNotes, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 11),
                TextField(
                  controller: notesController,
                  maxLines: 4,
                  decoration: InputDecoration(hintText: t.notesHint),
                  onChanged: app.setBookingNotes,
                ),
              ],
            ),
          ),
          StickyBottomBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: app.bookingSlot != null ? KColors.teal : KColors.disabled,
                  ),
                  onPressed: app.bookingSlot != null
                      ? () => context.push('/payment')
                      : () => ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(ar ? 'اختر موعد للمتابعة' : 'Pick a time to continue')),
                          ),
                  child: Text(app.bookingSlot != null ? t.continueLabel : t.chooseTime),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.meta,
    required this.selected,
    required this.onTap,
    this.alignStart = false,
  });

  final String title;
  final String meta;
  final bool selected;
  final VoidCallback onTap;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: alignStart ? double.infinity : null,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? KColors.tealTint : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? KColors.teal : KColors.cardBorder, width: 1.5),
        ),
        child: Row(
          children: [
            if (alignStart)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Icon(
                  selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: selected ? KColors.teal : KColors.dashedBorder,
                  size: 20,
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: selected ? KColors.teal : KColors.ink)),
                  const SizedBox(height: 4),
                  Text(meta, style: TextStyle(fontSize: 12, color: selected ? KColors.bodyText : KColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
