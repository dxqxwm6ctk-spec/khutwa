import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/review.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';
import '../../widgets/specialties.dart';

/// 07 Therapist profile: photo, name and verified badge, specialty and
/// licence line; a 3-column stats row; about, conditions and reviews; and a
/// sticky bar with the session price and "Book a session".
class PhysioScreen extends StatefulWidget {
  const PhysioScreen({super.key, required this.providerId});

  final String providerId;

  @override
  State<PhysioScreen> createState() => _PhysioScreenState();
}

class _PhysioScreenState extends State<PhysioScreen> {
  bool showAllReviews = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final app = pv.Provider.of<AppState>(context, listen: false);
    app.selectProvider(widget.providerId);
    app.loadSelectedProvider();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/search');

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;
    final providerId = widget.providerId;
    final p = app.selectedProviderDetail;
    final bookmarked = app.isBookmarked(providerId);

    final topBar = KTopBar(
      onBack: _back,
      actions: [
        if (p != null && app.isLoggedIn)
          IconButton(
            tooltip: t.saveTherapist,
            onPressed: () => app.toggleBookmark(providerId),
            icon: Icon(bookmarked ? TablerIcons.heart_filled : TablerIcons.heart, color: bookmarked ? k.clay : k.ink),
          ),
      ],
    );

    if (p == null) {
      return Scaffold(
        appBar: topBar,
        body: app.selectedProviderLoading
            ? const _ProfileSkeleton()
            : Padding(
                padding: const EdgeInsets.all(KSpace.screen),
                child: KErrorBlock(title: t.profileLoadError, body: t.loadErrorBody, onRetry: _load),
              ),
      );
    }

    final reviews = app.selectedProviderReviews.cast<Review>();
    final shown = showAllReviews ? reviews : reviews.take(3).toList();
    final section = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink);
    final cupping = p.category == kCupping;

    return Scaffold(
      appBar: topBar,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
        children: [
          Row(
            children: [
              KAvatar(initials: p.initials.pick(lang), size: 84, photoUrl: p.photoUrl),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(p.name.pick(lang), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: k.ink, height: 1.4)),
                        ),
                        if (!cupping) ...[
                          const SizedBox(width: 6),
                          Icon(TablerIcons.rosette_discount_check, size: 20, color: k.accent),
                        ],
                      ],
                    ),
                    Text(p.spec.pick(lang), style: TextStyle(fontSize: 15, color: k.ink2, height: 1.5)),
                    if (!cupping) ...[
                      const SizedBox(height: 2),
                      Text(t.licensedVerified, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: k.accentStrong)),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (cupping) ...[
            const SizedBox(height: 16),
            const KCuppingNotice(),
          ],
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: k.line))),
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _Stat(
                    value: p.rating.toStringAsFixed(1),
                    label: t.ratingsCount(p.reviewCount),
                    leading: Icon(TablerIcons.star_filled, size: 18, color: k.clay),
                  ),
                  VerticalDivider(color: k.line, width: 1),
                  _Stat(value: '${p.experienceYears}', label: t.yearsExperience),
                  VerticalDivider(color: k.line, width: 1),
                  _Stat(value: '${p.sessionsCount}', label: t.homeSessions),
                ],
              ),
            ),
          ),
          if (p.bio.pick(lang).isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(t.about, style: section),
            const SizedBox(height: 6),
            Text(p.bio.pick(lang), style: TextStyle(fontSize: 16, color: k.ink, height: 1.7)),
          ],
          if (p.tags.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(t.conditionsTreated, style: section),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in p.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: k.surfaceSunken, borderRadius: BorderRadius.circular(KRadius.sm)),
                    child: Text(tag.pick(lang), style: TextStyle(fontSize: 14, color: k.ink)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          KSectionHeader(
            title: t.reviews,
            action: reviews.length > 3 && !showAllReviews ? t.seeAll : null,
            onAction: () => setState(() => showAllReviews = true),
          ),
          if (reviews.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(t.noReviewsYet, style: TextStyle(fontSize: 15, color: k.ink2)),
            ),
          for (var i = 0; i < shown.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: i == shown.length - 1 ? null : Border(bottom: BorderSide(color: k.line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      KStars(stars: shown[i].stars),
                      const Spacer(),
                      Text(
                        [shown[i].name.pick(lang), shown[i].when.pick(lang)].where((s) => s.isNotEmpty).join(' · '),
                        style: TextStyle(fontSize: 13, color: k.ink2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(shown[i].text.pick(lang), style: TextStyle(fontSize: 15, color: k.ink, height: 1.6)),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: KStickyBar(
        label: t.sessionMinutes(60),
        value: '${money(p.price)} ${currency(ar)}',
        action: FilledButton(
          onPressed: () {
            app.selectProvider(providerId);
            app.resetBookingDraft();
            context.push('/booking');
          },
          child: Text(t.bookSession),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.leading});

  final String value;
  final String label;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 4)],
              Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: k.ink)),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: k.ink2)),
        ],
      ),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(KSpace.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              KSkeleton(height: 84, circle: true),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KSkeleton(width: 160, height: 20),
                    SizedBox(height: 10),
                    KSkeleton(width: 200, height: 14),
                    SizedBox(height: 8),
                    KSkeleton(width: 180, height: 12),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 28),
          KSkeleton(height: 56),
          SizedBox(height: 24),
          KSkeleton(width: 80, height: 18),
          SizedBox(height: 10),
          KSkeleton(height: 14),
          SizedBox(height: 8),
          KSkeleton(height: 14),
          SizedBox(height: 8),
          KSkeleton(width: 220, height: 14),
        ],
      ),
    );
  }
}
