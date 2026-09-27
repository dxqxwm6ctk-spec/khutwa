import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/family_member.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// Relations offered as chips (Arabic, English); "other" is typed.
const _relations = [
  ('الأم', 'Mother'),
  ('الأب', 'Father'),
  ('الزوج/ة', 'Spouse'),
  ('الابن', 'Son'),
  ('الابنة', 'Daughter'),
];

/// 18b: name, relation chips (or "Other" typed), age, and Save. Returns the
/// new member's id when one was added.
Future<String?> showAddFamilySheet(BuildContext context) async {
  final app = pv.Provider.of<AppState>(context, listen: false);
  final before = app.familyMembers.map((m) => m.id).toSet();
  final added = await showKSheet<bool>(context, builder: (_) => const _AddMemberSheet());
  if (added != true) return null;
  return app.familyMembers.where((m) => !before.contains(m.id)).firstOrNull?.id;
}

/// 18 Family: members with name, relation and age, and a tinted "Book for
/// them" button that starts a booking for that person.
class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      app.loadFamilyMembers();
      app.loadConfig();
    });
  }

  Future<void> _remove(AppState app, FamilyMember f) async {
    final t = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.removeMemberTitle(f.name.pick(app.lang))),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.keep)),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: ctx.k.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.remove),
          ),
        ],
      ),
    );
    if (ok == true) await app.deleteFamilyMember(f.id);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final members = app.familyMembers;

    return Scaffold(
      appBar: KTopBar(
        title: t.family,
        onBack: () => context.canPop() ? context.pop() : context.go('/me'),
        actions: [
          if (app.allowFamilyBookings)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(44, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                onPressed: () => showAddFamilySheet(context),
                icon: const Icon(TablerIcons.plus, size: 18),
                label: Text(t.addMember),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
        children: [
          Text(t.familyIntro, style: TextStyle(fontSize: 15, color: k.ink2, height: 1.6)),
          const SizedBox(height: 16),
          if (!app.allowFamilyBookings)
            KErrorBlock(title: t.familyUnavailable, body: t.familyUnavailableBody)
          else if (members.isEmpty && app.familyLoading)
            const KSkeleton(height: 140)
          else if (members.isEmpty)
            KEmptyState(
              icon: TablerIcons.users,
              title: t.noFamilyTitle,
              body: t.noFamilyBody,
              actionLabel: t.addMember,
              onAction: () => showAddFamilySheet(context),
            )
          else
            Container(
              decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.lg), border: Border.all(color: k.line)),
              child: Column(
                children: [
                  for (var i = 0; i < members.length; i++)
                    InkWell(
                      onLongPress: () => _remove(app, members[i]),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: k.line))),
                        child: Row(
                          children: [
                            KAvatar(initials: members[i].initials, size: 44),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(members[i].name.pick(lang), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
                                  Text(
                                    '${members[i].relation.pick(lang)} · ${t.yearsOld(members[i].age)}',
                                    style: TextStyle(fontSize: 14, color: k.ink2),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: t.remove,
                              onPressed: () => _remove(app, members[i]),
                              icon: Icon(TablerIcons.trash, size: 20, color: k.ink3),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                backgroundColor: k.accentSoft,
                                foregroundColor: k.accentStrong,
                                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              onPressed: () {
                                app.selectFamilyMember(members[i].id);
                                context.go('/search');
                              },
                              child: Text(t.bookForThem),
                            ),
                          ],
                        ),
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

class _AddMemberSheet extends StatefulWidget {
  const _AddMemberSheet();

  @override
  State<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<_AddMemberSheet> {
  final _name = TextEditingController();
  final _other = TextEditingController();
  final _age = TextEditingController();
  int? _relation; // index into _relations, or -1 for "other"
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _other.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context, listen: false);
    final years = int.tryParse(_age.text.trim());
    final other = _other.text.trim();
    if (_name.text.trim().length < 2 || _relation == null || (_relation == -1 && other.isEmpty) || years == null || years < 0 || years > 120) {
      setState(() => _error = t.familyFormError);
      return;
    }
    final (relAr, relEn) = _relation == -1 ? (other, other) : _relations[_relation!];
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await app.addFamilyMember(name: _name.text, relation: relAr, relationEn: relEn, age: years);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return KSheet(
      title: t.addFamilyTitle,
      primary: KPrimaryButton(label: t.save, loading: _saving, onPressed: _save),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KField(label: t.nameLabel, controller: _name, textInputAction: TextInputAction.next),
          const SizedBox(height: 16),
          Text(t.relationLabel, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _relations.length; i++)
                KChoiceChip(
                  label: ar ? _relations[i].$1 : _relations[i].$2,
                  selected: _relation == i,
                  onTap: () => setState(() => _relation = i),
                ),
              KChoiceChip(label: t.otherRelation, selected: _relation == -1, onTap: () => setState(() => _relation = -1)),
            ],
          ),
          if (_relation == -1) ...[
            const SizedBox(height: 10),
            TextField(controller: _other, decoration: InputDecoration(hintText: t.relationHint)),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(width: 140, child: KField(label: t.ageLabel, controller: _age, keyboardType: TextInputType.number)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(TablerIcons.alert_circle, size: 16, color: k.error),
                const SizedBox(width: 6),
                Expanded(child: Text(_error!, style: TextStyle(fontSize: 14, color: k.error))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
