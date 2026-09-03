import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/fake_map.dart';

class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  int eta = 14;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (eta > 1) setState(() => eta -= 1);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (app.selectedProviderDetail == null && app.selectedProviderId.isNotEmpty) {
        app.loadSelectedProvider();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final ar = lang == 'ar';
    final p = app.selectedProviderDetail;
    final arrived = eta <= 4;
    final step = arrived ? 3 : 2;

    if (p == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final steps = [
      (t.stepConfirmed, ar ? '٤:٤٨ م' : '4:48 PM'),
      (t.stepOnTheWay, arrived ? (ar ? 'وصل قريب من بابك' : 'Almost at your door') : (ar ? 'يتحرك الآن' : 'Leaving now')),
      (t.stepArrived, ar ? '٦٠ دقيقة' : '60 minutes'),
      (t.stepComplete, ar ? 'بعد الجلسة' : 'After the session'),
    ];

    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 280,
            child: FakeMapBackground(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Material(
                        color: KColors.bg,
                        borderRadius: BorderRadius.circular(13),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(13),
                          onTap: () => context.pop(),
                          child: const SizedBox(width: 40, height: 40, child: Icon(Icons.arrow_back_rounded)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: KColors.bg,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: KColors.cardBorder),
                        ),
                        child: Text(
                          arrived ? (ar ? 'وصل — على الباب' : 'Arrived — at your door') : t.arrivesIn(eta),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: KColors.teal),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              transform: Matrix4.translationValues(0, -26, 0),
              decoration: const BoxDecoration(
                color: KColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
              child: ListView(
                children: [
                  Center(
                    child: Container(width: 44, height: 4, decoration: BoxDecoration(color: KColors.dashedBorder, borderRadius: BorderRadius.circular(99))),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    arrived ? (ar ? '${p.name.pick(lang)} وصلت' : '${p.name.pick(lang)} has arrived') : (ar ? '${p.name.pick(lang)} في الطريق إلك' : '${p.name.pick(lang)} is on the way'),
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 20),
                  for (var i = 0; i < steps.length; i++)
                    _TimelineStep(
                      title: steps[i].$1,
                      meta: steps[i].$2,
                      done: i < step,
                      active: i == step - 1,
                      last: i == steps.length - 1,
                    ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.cardBorder)),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: KColors.tealTint,
                          child: Text(p.initials.pick(lang), style: const TextStyle(color: KColors.teal, fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(p.name.pick(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                        Material(
                          color: KColors.tealTint,
                          borderRadius: BorderRadius.circular(15),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.callTherapist))),
                            child: const SizedBox(width: 46, height: 46, child: Icon(Icons.call_outlined, color: KColors.teal)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: KColors.teal,
                          borderRadius: BorderRadius.circular(15),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () => context.push('/chat'),
                            child: const SizedBox(width: 46, height: 46, child: Icon(Icons.chat_bubble_outline_rounded, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.toastCancelled)));
                        context.pop();
                      },
                      child: Text(t.cancelBooking, style: const TextStyle(color: KColors.error, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.title, required this.meta, required this.done, required this.active, required this.last});

  final String title;
  final String meta;
  final bool done;
  final bool active;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final on = done || active;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: on ? KColors.teal : KColors.surfaceMuted,
                  shape: BoxShape.circle,
                  border: Border.all(color: on ? KColors.teal : KColors.dashedBorder, width: 2),
                ),
                child: done ? const Icon(Icons.check_rounded, size: 12, color: Colors.white) : null,
              ),
              if (!last) Expanded(child: Container(width: 2, color: done ? KColors.teal : KColors.cardBorder)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14.5, fontWeight: active ? FontWeight.w700 : FontWeight.w600, color: on ? KColors.ink : KColors.mutedFainter)),
                  Text(meta, style: const TextStyle(fontSize: 12.5, color: KColors.mutedFaint)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
