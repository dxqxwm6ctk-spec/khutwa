import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/provider.dart' as model;
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/pill_chip.dart';
import '../../widgets/provider_card.dart';

enum SortOption { nearest, rating, price }

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';
  String specialty = 'all';
  String gender = 'all';
  SortOption sort = SortOption.nearest;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (app.providers.isEmpty) app.loadProviders();
      if (app.isLoggedIn && !app.addressesLoaded) app.loadAddresses();
    });
  }

  List<model.Provider> get _results {
    final q = query.trim().toLowerCase();
    final app = pv.Provider.of<AppState>(context, listen: false);
    var list = app.providers.where((p) {
      if (gender != 'all' && p.gender != gender) return false;
      if (specialty != 'all' && p.category != specialty) return false;
      if (q.isEmpty) return true;
      final haystack = [p.name.ar, p.name.en, p.spec.ar, p.spec.en, p.area.ar, p.area.en].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
    list.sort((a, b) {
      switch (sort) {
        case SortOption.nearest:
          // Unknown distances (no coordinates on either side) sort last,
          // then by rating so the order is still meaningful.
          final da = app.distanceTo(a), db = app.distanceTo(b);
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

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FilterSheet(
        specialty: specialty,
        gender: gender,
        sort: sort,
        onApply: (spec, gen, srt) => setState(() {
          specialty = spec;
          gender = gen;
          sort = srt;
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    // A specialty tile on the home screen opens this tab pre-filtered.
    final picked = app.takeSearchSpecialty();
    if (picked != null) specialty = picked;
    final results = _results;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.navSearch),
        actions: [
          IconButton(icon: const Icon(Icons.map_outlined), onPressed: () => context.push('/map')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: t.searchHint,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    ),
                    onChanged: (v) => setState(() => query = v),
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: KColors.teal,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _openFilters,
                    child: const SizedBox(width: 44, height: 44, child: Icon(Icons.tune_rounded, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${results.length} ${lang == "ar" ? "أخصائي متاح" : "therapists available"}',
                style: const TextStyle(fontSize: 13, color: KColors.muted),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: results.isEmpty && app.providersLoading
                ? const Center(child: CircularProgressIndicator())
                : results.isEmpty
                ? _EmptyResults(t: t, onClear: () => setState(() {
                    query = '';
                    specialty = 'all';
                    gender = 'all';
                  }))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: results.length,
                    separatorBuilder: (context, i) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final p = results[i];
                      return ProviderCard(
                        provider: p,
                        lang: lang,
                        distanceKm: app.distanceTo(p),
                        onTap: () {
                          app.selectProvider(p.id);
                          context.push('/physio/${p.id}');
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.t, required this.onClear});

  final AppLocalizations t;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(color: KColors.surfaceMuted, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.search_off_rounded, color: KColors.mutedFaint),
            ),
            const SizedBox(height: 14),
            Text(t.noResults, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 18),
            ElevatedButton(onPressed: onClear, child: Text(t.reset)),
          ],
        ),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.specialty,
    required this.gender,
    required this.sort,
    required this.onApply,
  });

  final String specialty;
  final String gender;
  final SortOption sort;
  final void Function(String specialty, String gender, SortOption sort) onApply;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String specialty = widget.specialty;
  late String gender = widget.gender;
  late SortOption sort = widget.sort;

  static const _specialties = ['all', 'back', 'sports', 'postop', 'neuro', 'peds'];

  String _specLabel(String id, bool ar) => switch (id) {
        'all' => ar ? 'الكل' : 'All',
        'back' => ar ? 'آلام الظهر' : 'Back & neck',
        'sports' => ar ? 'إصابات رياضية' : 'Sports',
        'postop' => ar ? 'ما بعد الجراحة' : 'Post-surgery',
        'neuro' => ar ? 'أعصاب' : 'Neuro',
        'peds' => ar ? 'أطفال' : 'Paediatrics',
        _ => id,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final ar = app.isArabic;

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
        decoration: const BoxDecoration(
          color: KColors.bg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t.filters, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.pop()),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.specialty, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _specialties
                  .map((s) => PillChip(
                        label: _specLabel(s, ar),
                        selected: specialty == s,
                        onTap: () => setState(() => specialty = s),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 18),
            Text(t.gender, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: PillChip(label: t.all, selected: gender == 'all', onTap: () => setState(() => gender = 'all'))),
                const SizedBox(width: 8),
                Expanded(child: PillChip(label: t.female, selected: gender == 'f', onTap: () => setState(() => gender = 'f'))),
                const SizedBox(width: 8),
                Expanded(child: PillChip(label: t.male, selected: gender == 'm', onTap: () => setState(() => gender = 'm'))),
              ],
            ),
            const SizedBox(height: 18),
            Text(t.sortBy, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: PillChip(label: t.nearest, selected: sort == SortOption.nearest, onTap: () => setState(() => sort = SortOption.nearest))),
                const SizedBox(width: 8),
                Expanded(child: PillChip(label: t.topRated, selected: sort == SortOption.rating, onTap: () => setState(() => sort = SortOption.rating))),
                const SizedBox(width: 8),
                Expanded(child: PillChip(label: t.priceLowToHigh, selected: sort == SortOption.price, onTap: () => setState(() => sort = SortOption.price))),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() {
                      specialty = 'all';
                      gender = 'all';
                      sort = SortOption.nearest;
                    }),
                    child: Text(t.reset),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(specialty, gender, sort);
                      context.pop();
                    },
                    child: Text(t.apply),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
