import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../models/family_member.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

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

  Future<void> _add(BuildContext context, AppState app, bool ar) async {
    final name = TextEditingController();
    final relation = TextEditingController();
    final age = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ar ? 'إضافة فرد' : 'Add a family member', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            TextField(controller: name, decoration: InputDecoration(hintText: ar ? 'الاسم' : 'Name')),
            const SizedBox(height: 10),
            TextField(controller: relation, decoration: InputDecoration(hintText: ar ? 'صلة القرابة (مثلاً: الوالدة)' : 'Relation (e.g. Mother)')),
            const SizedBox(height: 10),
            TextField(controller: age, keyboardType: TextInputType.number, decoration: InputDecoration(hintText: ar ? 'العمر' : 'Age')),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final years = int.tryParse(age.text.trim());
                if (name.text.trim().isEmpty || relation.text.trim().isEmpty || years == null || years < 0 || years > 120) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(content: Text(ar ? 'أكمل الاسم والصلة والعمر' : 'Fill in name, relation and age')),
                  );
                  return;
                }
                if (await app.addFamilyMember(name: name.text, relation: relation.text, age: years) && ctx.mounted) {
                  Navigator.of(ctx).pop();
                }
              },
              child: Text(ar ? 'حفظ' : 'Save'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    relation.dispose();
    age.dispose();
  }

  Future<void> _remove(BuildContext context, AppState app, FamilyMember f, bool ar) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ar ? 'حذف ${f.name.pick(app.lang)}؟' : 'Remove ${f.name.pick(app.lang)}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ar ? 'تراجع' : 'Keep')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ar ? 'حذف' : 'Remove', style: const TextStyle(color: KColors.error))),
        ],
      ),
    );
    if (ok == true) await app.deleteFamilyMember(f.id);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final ar = lang == 'ar';
    final selfName = app.userName ?? '';
    final members = <FamilyMember>[
      FamilyMember(
        id: 'self',
        initials: selfName.isEmpty ? '?' : selfName.substring(0, 1),
        name: Bi(selfName, selfName),
        relation: const Bi('أنا', 'Me'),
        age: 0,
        hasActivePlan: false,
      ),
      if (app.allowFamilyBookings) ...app.familyMembers,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(t.family)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            ar ? 'احجز لأي فرد من نفس الحساب — كل واحد بملف وخطة مستقلة.' : 'Book for anyone from the same account — each keeps their own file and plan.',
            style: const TextStyle(fontSize: 13.5, color: KColors.muted, height: 1.7),
          ),
          const SizedBox(height: 18),
          if (!app.allowFamilyBookings)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(ar ? 'الحجز لأفراد العائلة غير متاح حالياً.' : 'Booking for family members is currently unavailable.',
                  style: const TextStyle(fontSize: 13, color: KColors.error)),
            ),
          for (final f in members) ...[
            GestureDetector(
              onTap: () => app.selectFamilyMember(f.id),
              child: Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: app.selectedFamilyMemberId == f.id ? KColors.teal : KColors.cardBorder,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: f.id == 'self' ? KColors.orangeTint : KColors.tealTint,
                          child: Text(f.initials, style: TextStyle(color: f.id == 'self' ? KColors.orange : KColors.teal, fontWeight: FontWeight.w700, fontSize: 14)),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(f.name.pick(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                    decoration: BoxDecoration(color: KColors.bg, borderRadius: BorderRadius.circular(99)),
                                    child: Text(f.relation.pick(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: KColors.muted)),
                                  ),
                                ],
                              ),
                              if (f.id != 'self')
                              Text(
                                '${ar ? "العمر" : "Age"} ${localizeNumber(f.age, lang)} ${ar ? "سنة" : "yrs"}',
                                style: const TextStyle(fontSize: 12, color: KColors.mutedFaint),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        if (f.id != 'self')
                          TextButton.icon(
                            onPressed: () => _remove(context, app, f, ar),
                            icon: const Icon(Icons.delete_outline_rounded, size: 18, color: KColors.mutedFaint),
                            label: Text(ar ? 'حذف' : 'Remove', style: const TextStyle(color: KColors.mutedFaint)),
                          ),
                        const Spacer(),
                        const SizedBox(width: 9),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 15)),
                          onPressed: () {
                            app.selectFamilyMember(f.id);
                            context.go('/search');
                          },
                          child: Text(f.id == 'self' ? (ar ? 'احجز لي' : 'Book for me') : t.bookForThem, style: const TextStyle(fontSize: 13.5)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (app.allowFamilyBookings)
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: () => _add(context, app, ar),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: KColors.dashedBorder, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_rounded, size: 18, color: KColors.teal),
                    const SizedBox(width: 8),
                    Text(t.addFamilyMember, style: const TextStyle(fontWeight: FontWeight.w700, color: KColors.teal, fontSize: 14.5)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(18)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 17, color: KColors.teal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    ar ? 'حجزك لفرد عائلة يشاركه التقارير والخطة معك.' : 'Booking for a family member shares their reports and plan with you.',
                    style: const TextStyle(fontSize: 12.5, color: Color(0xFF3D5B56), height: 1.7),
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
