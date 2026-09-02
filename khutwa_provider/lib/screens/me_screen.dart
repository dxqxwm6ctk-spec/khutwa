import 'package:flutter/material.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class MeScreen extends StatelessWidget {
  final AppState appState;
  final Strings t;
  const MeScreen({super.key, required this.appState, required this.t});

  @override
  Widget build(BuildContext context) {
    final arabic = appState.arabic;
    final meRows = [
      (arabic ? 'و' : 'H', t.rowAvail, t.rowAvailM),
      (arabic ? 'ن' : 'Z', t.rowZone, t.rowZoneM),
      (arabic ? 'ت' : 'S', t.rowSpec, t.rowSpecM),
      (arabic ? 'ر' : 'L', t.rowLicense, t.rowLicenseM),
      (arabic ? 'ب' : 'B', t.rowBank, t.rowBankM),
      (arabic ? 'م' : '?', t.rowHelp, t.rowHelpM),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
              child: Text(t.myProfile, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(22)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(18)),
                              child: Text(t.meInitials, style: const TextStyle(color: AppColors.bgCream, fontSize: 17, fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(t.meName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.bgCream)),
                                  const SizedBox(height: 4),
                                  Text(t.meSpec, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.66), height: 1.5)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(99)),
                              child: Text(t.verified, style: const TextStyle(color: AppColors.bgCream, fontSize: 11, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Container(
                            padding: const EdgeInsets.only(top: 14),
                            decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.14)))),
                            child: Row(
                              children: [
                                _MeStat(value: arabic ? '4.9' : '4.9', label: t.statRating, color: AppColors.gold),
                                _MeStat(value: '640+', label: t.statTotal, color: AppColors.bgCream),
                                _MeStat(value: arabic ? '94٪' : '94%', label: t.statAccept, color: AppColors.bgCream),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.cardBorder)),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divider))),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: AppColors.tint, borderRadius: BorderRadius.circular(12)),
                                child: const Text('A', style: TextStyle(color: AppColors.teal, fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(t.language, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
                                    const SizedBox(height: 2),
                                    Text(t.languageMeta, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: AppColors.mutedLight)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(color: AppColors.chip, borderRadius: BorderRadius.circular(11)),
                                child: Row(
                                  children: [
                                    _LangChip(label: 'ع', selected: arabic, onTap: () => appState.toggleLanguage(true)),
                                    _LangChip(label: 'EN', selected: !arabic, onTap: () => appState.toggleLanguage(false)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (var i = 0; i < meRows.length; i++)
                          InkWell(
                            onTap: () => appState.showToast(t.tRow),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divider))),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: AppColors.tint, borderRadius: BorderRadius.circular(12)),
                                    child: Text(meRows[i].$1, style: const TextStyle(color: AppColors.teal, fontSize: 14, fontWeight: FontWeight.w600)),
                                  ),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(meRows[i].$2, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
                                        const SizedBox(height: 2),
                                        Text(meRows[i].$3, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: AppColors.mutedLight)),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right, color: Color(0xFFC4B9A8)),
                                ],
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: AppColors.tint, borderRadius: BorderRadius.circular(12)),
                                child: Text(arabic ? 'ق' : 'A', style: const TextStyle(color: AppColors.teal, fontSize: 14, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(t.autoAccept, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
                                    const SizedBox(height: 2),
                                    Text(t.autoAcceptMeta, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: AppColors.mutedLight)),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: appState.toggleAutoAccept,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 50,
                                  height: 30,
                                  padding: const EdgeInsets.all(3),
                                  alignment: appState.autoAccept ? Alignment.centerLeft : Alignment.centerRight,
                                  decoration: BoxDecoration(
                                    color: appState.autoAccept ? AppColors.teal : AppColors.trackOff,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Container(width: 24, height: 24, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(child: Text(t.version, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: AppColors.mutedLighter))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MeStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _MeStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color)),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.6), height: 1.4)),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LangChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: selected ? AppColors.teal : Colors.transparent, borderRadius: BorderRadius.circular(9)),
        child: Text(label, style: TextStyle(color: selected ? AppColors.bgCream : AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
