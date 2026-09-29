import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../models/provider.dart' as model;
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';
import '../../widgets/specialties.dart';

enum SortOption { nearest, rating, price }

/// The search filters: specialties (multi-select), therapist gender
/// ('all', 'f' or 'm') and sort order.
class SearchFilters {
  const SearchFilters({this.specialties = const {}, this.gender = 'all', this.sort = SortOption.nearest});

  final Set<String> specialties;
  final String gender;
  final SortOption sort;

  /// Filters that show as removable chips (sort isn't one of them).
  int get activeCount => specialties.length + (gender == 'all' ? 0 : 1);

  SearchFilters copyWith({Set<String>? specialties, String? gender, SortOption? sort}) => SearchFilters(
        specialties: specialties ?? this.specialties,
        gender: gender ?? this.gender,
        sort: sort ?? this.sort,
      );
}

/// Applies [query] and [f] to [all], sorted as [f] asks.
List<model.Provider> filterTherapists(
  List<model.Provider> all,
  String query,
  SearchFilters f,
  double? Function(model.Provider) distanceTo,
) {
  final q = query.trim().toLowerCase();
  final list = all.where((p) {
    if (f.gender != 'all' && p.gender != f.gender) return false;
    if (f.specialties.isNotEmpty && !f.specialties.contains(p.category)) return false;
    if (q.isEmpty) return true;
    final haystack = [p.name.ar, p.name.en, p.spec.ar, p.spec.en, p.area.ar, p.area.en].join(' ').toLowerCase();
    return haystack.contains(q);
  }).toList();
  list.sort((a, b) {
    switch (f.sort) {
      case SortOption.nearest:
        // Unknown distances (no coordinates on either side) sort last,
        // then by rating so the order is still meaningful.
        final da = distanceTo(a), db = distanceTo(b);
        if (da != null && db != null) return da.compareTo(db);
        if (da != null) return -1;
        if (db != null) return 1;
        return b.rating.compareTo(a.rating);
      case SortOption.rating:
        return b.rating.compareTo(a.rating);
      case SortOption.price:
        return a.price.compareTo(b.price);
    }
  });
  return list;
}

/// 05 Search: a search field with a filter button (count badge), removable
/// filter chips, the result count and sort, the therapist list, and a
/// floating "Show map" pill. 05c covers the empty and loading states.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  SearchFilters filters = const SearchFilters();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (app.providers.isEmpty) app.loadProviders();
      if (app.isLoggedIn && !app.addressesLoaded) app.loadAddresses();
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _openFilters() {
    final app = pv.Provider.of<AppState>(context, listen: false);
    showKSheet<SearchFilters>(
      context,
      builder: (_) => _FilterSheet(
        initial: filters,
        countFor: (f) => filterTherapists(app.providers, _query.text, f, app.distanceTo).length,
      ),
    ).then((f) {
      if (f != null) setState(() => filters = f);
    });
  }

  void _reset() => setState(() {
        _query.clear();
        filters = const SearchFilters();
      });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;

    // A specialty tile on the home screen opens this tab pre-filtered.
    final picked = app.takeSearchSpecialty();
    if (picked != null) {
      filters = filters.copyWith(specialties: picked == 'all' ? {} : {picked});
    }
    final results = filterTherapists(app.providers, _query.text, filters, app.distanceTo);
    final loading = app.providers.isEmpty && app.providersLoading;
    final failed = app.providers.isEmpty && app.providersError && !app.providersLoading;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 0),
                  child: Row(
                    children: [
                      Expanded(child: _QueryField(controller: _query, hint: t.searchHint, clearLabel: t.clearSearch)),
                      const SizedBox(width: 10),
                      _FilterButton(count: filters.activeCount, label: t.filterTitle, onTap: _openFilters),
                    ],
                  ),
                ),
                if (filters.activeCount > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final id in filters.specialties)
                          KFilterChip(
                            label: specialtyLabel(id).pick(lang),
                            onRemove: () => setState(() => filters = filters.copyWith(specialties: {...filters.specialties}..remove(id))),
                          ),
                        if (filters.gender != 'all')
                          KFilterChip(
                            label: filters.gender == 'f' ? t.femaleTherapist : t.maleTherapist,
                            onRemove: () => setState(() => filters = filters.copyWith(gender: 'all')),
                          ),
                      ],
                    ),
                  ),
                if (!loading && !failed && results.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(KSpace.screen, 8, 8, 0),
                    child: Row(
                      children: [
                        Expanded(child: Text(t.therapistCount(results.length), style: TextStyle(fontSize: 14, color: k.ink2))),
                        _SortMenu(value: filters.sort, onChanged: (s) => setState(() => filters = filters.copyWith(sort: s))),
                      ],
                    ),
                  ),
                Expanded(
                  child: loading
                      ? ListView(
                          padding: const EdgeInsets.symmetric(horizontal: KSpace.screen),
                          children: [for (var i = 0; i < 5; i++) const KTherapistRowSkeleton()],
                        )
                      : failed
                          ? ListView(
                              padding: const EdgeInsets.all(KSpace.screen),
                              children: [
                                KErrorBlock(title: t.loadErrorTitle, body: t.loadErrorBody, onRetry: app.loadProviders),
                              ],
                            )
                          : results.isEmpty
                              ? SingleChildScrollView(
                                  child: KEmptyState(
                                    icon: TablerIcons.filter_off,
                                    title: t.noMatchTitle,
                                    body: t.noMatchBody,
                                    actionLabel: t.resetFilters,
                                    onAction: _reset,
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: app.loadProviders,
                                  child: ListView.builder(
                                    padding: const EdgeInsets.fromLTRB(KSpace.screen, 0, KSpace.screen, 88),
                                    itemCount: results.length,
                                    itemBuilder: (context, i) {
                                      final p = results[i];
                                      final km = app.distanceTo(p);
                                      return KTherapistRow(
                                        initials: p.initials.pick(lang),
                                        photoUrl: p.photoUrl,
                                        unlicensed: !p.mohLicensed,
                                        student: p.isStudent,
                                        name: p.name.pick(lang),
                                        specialty: p.spec.pick(lang),
                                        rating: p.rating.toStringAsFixed(1),
                                        reviewCount: localizeNumber(p.reviewCount, lang),
                                        price: localizeNumber(p.price, lang),
                                        distance: km == null ? null : '${km.toStringAsFixed(1)} ${ar ? 'كم' : 'km'}',
                                        nextAvailable: p.next.pick(lang),
                                        divider: i < results.length - 1,
                                        onTap: () {
                                          app.selectProvider(p.id);
                                          context.push('/physio/${p.id}');
                                        },
                                      );
                                    },
                                  ),
                                ),
                ),
              ],
            ),
            if (results.isNotEmpty)
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: k.ink,
                      foregroundColor: k.bg,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      shape: const StadiumBorder(),
                      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    onPressed: () => context.push('/map'),
                    icon: const Icon(TablerIcons.map_2, size: 20),
                    label: Text(t.showMap),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QueryField extends StatelessWidget {
  const _QueryField({required this.controller, required this.hint, required this.clearLabel});

  final TextEditingController controller;
  final String hint;
  final String clearLabel;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return SizedBox(
      height: 52,
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        style: TextStyle(fontSize: 17, color: k.ink),
        decoration: InputDecoration(
          hintText: hint,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: Icon(TablerIcons.search, size: 22, color: k.ink2),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: clearLabel,
                  onPressed: controller.clear,
                  icon: Icon(TablerIcons.x, size: 20, color: k.ink3),
                ),
        ),
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.label, required this.onTap});

  final int count;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        KIconButton(icon: TablerIcons.adjustments_horizontal, tooltip: label, size: 52, borderColor: k.lineStrong, onPressed: onTap),
        if (count > 0)
          PositionedDirectional(
            top: -6,
            end: -6,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: k.ink, shape: BoxShape.circle, border: Border.all(color: k.bg, width: 2)),
              child: Text('$count', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: k.bg)),
            ),
          ),
      ],
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.value, required this.onChanged});

  final SortOption value;
  final ValueChanged<SortOption> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    String label(SortOption s) => switch (s) {
          SortOption.nearest => t.sortNearestFirst,
          SortOption.rating => t.sortTopRatedFirst,
          SortOption.price => t.sortCheapestFirst,
        };
    return PopupMenuButton<SortOption>(
      tooltip: t.sortBy,
      initialValue: value,
      onSelected: onChanged,
      color: k.surface,
      itemBuilder: (_) => [for (final s in SortOption.values) PopupMenuItem(value: s, child: Text(label(s)))],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label(value), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: k.ink)),
            const SizedBox(width: 4),
            Icon(TablerIcons.chevron_down, size: 16, color: k.ink),
          ],
        ),
      ),
    );
  }
}

/// 05b Filters sheet: specialty chips, a gender segmented control, the sort
/// list, and "Reset" / "Apply · N therapists" with a live count.
class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.countFor});

  final SearchFilters initial;
  final int Function(SearchFilters) countFor;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late SearchFilters f = widget.initial;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final lang = Localizations.localeOf(context).languageCode;

    return KSheet(
      title: t.filterTitle,
      secondary: OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), padding: const EdgeInsets.symmetric(horizontal: 8)),
        onPressed: () => setState(() => f = const SearchFilters()),
        child: Text(t.reset),
      ),
      primary: FilledButton(
        onPressed: () => Navigator.of(context).pop(f),
        child: Text(t.applyWithCount(t.therapistCount(widget.countFor(f)))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KLabel(t.specialty),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in kSpecialties)
                KChoiceChip(
                  label: s.$2.pick(lang),
                  selected: f.specialties.contains(s.$1),
                  onTap: () => setState(() {
                    final next = {...f.specialties};
                    if (!next.remove(s.$1)) next.add(s.$1);
                    f = f.copyWith(specialties: next);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 20),
          KLabel(t.therapistGender),
          KSegmented<String>(
            height: 44,
            expand: true,
            segments: [('all', t.all), ('m', t.male), ('f', t.female)],
            selected: f.gender,
            onChanged: (g) => setState(() => f = f.copyWith(gender: g)),
          ),
          const SizedBox(height: 20),
          KLabel(t.sortBy),
          for (final (s, label) in [
            (SortOption.nearest, t.nearest),
            (SortOption.rating, t.topRated),
            (SortOption.price, t.priceLowToHigh),
          ])
            InkWell(
              onTap: () => setState(() => f = f.copyWith(sort: s)),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  border: s == SortOption.price ? null : Border(bottom: BorderSide(color: k.line)),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(label, style: TextStyle(fontSize: 16, color: k.ink))),
                    if (f.sort == s) Icon(TablerIcons.check, size: 20, color: k.accent),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
