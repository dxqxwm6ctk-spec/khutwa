import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/provider_card.dart';
import '../../widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _specialties = [
    ('back', Bi('آلام الظهر والرقبة', 'Back & neck pain'), Icons.accessibility_new_rounded, KColors.tealTint, KColors.teal),
    ('sports', Bi('إصابات رياضية', 'Sports injuries'), Icons.sports_handball_rounded, KColors.orangeTint, KColors.orange),
    ('postop', Bi('ما بعد الجراحة', 'Post-surgery'), Icons.healing_rounded, KColors.successTint, KColors.success),
    ('neuro', Bi('أعصاب وسكتة', 'Neuro & stroke'), Icons.psychology_alt_rounded, Color(0xFFF1EDDF), Color(0xFF9A7B1F)),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      app.loadProviders();
      app.loadBookings();
      app.loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final topRated = (List.of(app.providers)..sort((a, b) => b.rating.compareTo(a.rating))).take(3).toList();
    final nextBooking = app.upcomingBookings.isNotEmpty ? app.upcomingBookings.first : null;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [KColors.teal, KColors.tealDark],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang == 'ar' ? 'مساء الخير' : 'Good evening',
                              style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.66)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              app.userName?.isNotEmpty == true ? app.userName! : (lang == 'ar' ? 'ضيف' : 'Guest'),
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.place_outlined, size: 13, color: Colors.white.withValues(alpha: 0.7)),
                                const SizedBox(width: 4),
                                Text(
                                  lang == 'ar' ? 'خلدا، عمّان' : 'Khalda, Amman',
                                  style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.7)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => context.push('/notifs'),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: Stack(
                            children: [
                              const Center(child: Icon(Icons.notifications_outlined, color: Colors.white, size: 20)),
                              if (app.unreadNotificationCount > 0)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(color: KColors.orange, shape: BoxShape.circle),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.go('/search'),
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, color: KColors.teal, size: 20),
                          const SizedBox(width: 10),
                          Text(t.searchHint, style: const TextStyle(color: KColors.muted, fontSize: 14.5)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: t.quickSpecialtiesTitle),
                const SizedBox(height: 13),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 11,
                  crossAxisSpacing: 11,
                  childAspectRatio: 1.5,
                  children: _specialties.map((s) {
                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => context.go('/search'),
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: KColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(color: s.$4, borderRadius: BorderRadius.circular(12)),
                                child: Icon(s.$3, color: s.$5, size: 19),
                              ),
                              const Spacer(),
                              Text(
                                s.$2.pick(lang),
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: KColors.ink),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (nextBooking != null) ...[
                  const SizedBox(height: 26),
                  Text(lang == 'ar' ? 'موعدك القادم' : 'Your next appointment',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: KColors.ink)),
                  const SizedBox(height: 13),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: KColors.ink, borderRadius: BorderRadius.circular(22)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: KColors.orange,
                              child: Text(nextBooking.providerInitials.pick(lang),
                                  style: const TextStyle(color: KColors.orangeTint, fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(nextBooking.providerName.pick(lang),
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15.5)),
                                  Text(nextBooking.detail.pick(lang),
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12.5)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: KColors.tealDark,
                                  minimumSize: const Size.fromHeight(44),
                                ),
                                onPressed: () {
                                  app.openTracking(nextBooking.id, nextBooking.providerId);
                                  context.push('/track');
                                },
                                child: Text(t.trackSession, style: const TextStyle(fontSize: 14)),
                              ),
                            ),
                            const SizedBox(width: 9),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
                                minimumSize: const Size(52, 44),
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: () {
                                app.selectProvider(nextBooking.providerId);
                                context.push('/chat');
                              },
                              child: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 26),
                SectionHeader(title: t.topRated, action: lang == 'ar' ? 'الكل' : 'See all', onAction: () => context.go('/search')),
                const SizedBox(height: 13),
                for (final p in topRated) ...[
                  ProviderCard(
                    distanceKm: app.distanceTo(p),
                    provider: p,
                    lang: lang,
                    onTap: () {
                      app.selectProvider(p.id);
                      context.push('/physio/${p.id}');
                    },
                  ),
                  const SizedBox(height: 11),
                ],
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: KColors.orangeTint,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: KColors.orangeBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: KColors.orange, borderRadius: BorderRadius.circular(13)),
                        child: const Icon(Icons.shield_outlined, color: KColors.orangeTint, size: 19),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(lang == 'ar' ? 'تأميني الصحي مقبول؟' : 'Is my insurance accepted?',
                                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: KColors.orangeTextDark)),
                            Text(lang == 'ar' ? 'افحص التغطية قبل الحجز في ثانية' : 'Check your coverage before booking',
                                style: const TextStyle(fontSize: 12.5, color: KColors.orangeTextSoft)),
                          ],
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: KColors.orange,
                          foregroundColor: KColors.orangeTint,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        ),
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(lang == 'ar' ? 'تأمين الشركة الأولى مقبول' : 'First Insurance accepted')),
                        ),
                        child: Text(lang == 'ar' ? 'افحص' : 'Check', style: const TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
