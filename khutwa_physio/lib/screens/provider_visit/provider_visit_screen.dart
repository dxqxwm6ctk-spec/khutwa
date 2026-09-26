import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/links.dart';
import '../../l10n/app_localizations.dart';
import '../../models/visit.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/khutwa_map.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/reschedule_sheet.dart';

/// Provider (therapist) visit detail: patient card, note, attachments, and
/// arrive/start-session actions. Ported from khutwa_provider's
/// screens/visit_detail_screen.dart. Pushed at `/provider/visit`, reading
/// the active visit from AppState.currentVisit (set by openVisit()).
class ProviderVisitScreen extends StatelessWidget {
  const ProviderVisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final visit = app.currentVisit;
    final arabic = app.isArabic;
    final tagBg = visit.status == VisitStatus.enRoute
        ? KColors.orangeTint
        : visit.status == VisitStatus.done
            ? KColors.successTint
            : KColors.tealTint;
    final tagFg = visit.status == VisitStatus.enRoute
        ? KColors.orange
        : visit.status == VisitStatus.done
            ? KColors.success
            : KColors.teal;
    final statusLabel = visit.status == VisitStatus.enRoute
        ? (visit.hasArrived ? t.providerStLive : t.providerStEnRoute)
        : visit.status == VisitStatus.done
            ? t.providerStDone
            : t.providerStNext;

    final rows = [
      (t.providerRowPatient, arabic ? visit.nameAr : visit.nameEn, FontWeight.w600, KColors.ink),
      (t.providerRowCondition, arabic ? visit.conditionAr : visit.conditionEn, FontWeight.w400, const Color(0xFF4F6663)),
      (t.providerRowSession, '${arabic ? "اليوم" : "Today"} ${arabic ? visit.timeAr : visit.timeEn}', FontWeight.w400, const Color(0xFF4F6663)),
      (t.providerRowAddress, _address(visit, arabic), FontWeight.w400, const Color(0xFF4F6663)),
      (t.providerRowFee, t.providerMoneyJod(visit.fee), FontWeight.w600, KColors.teal),
      (arabic ? 'تحصّل نقداً' : 'Collect in cash', _collectLine(t, visit, arabic), FontWeight.w600, KColors.orange),
      (t.providerRowPay, visit.paidCash ? t.providerPaidCash : t.providerPaidCard, FontWeight.w400, const Color(0xFF4F6663)),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: KColors.cardBorder))),
              child: Row(
                children: [
                  _BackButton(onTap: () => context.pop()),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.providerVisitDetails, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('${arabic ? "اليوم" : "Today"} ${arabic ? visit.timeAr : visit.timeEn} — ${arabic ? visit.durAr : visit.durEn}',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: KColors.muted)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(99)),
                    child: Text(statusLabel, style: TextStyle(color: tagFg, fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.cardBorder)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(17)),
                                child: Text(arabic ? visit.initialsAr : visit.initialsEn,
                                    style: const TextStyle(color: KColors.teal, fontSize: 15, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(arabic ? visit.nameAr : visit.nameEn, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text(arabic ? visit.areaAr : visit.areaEn, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: KColors.muted)),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () async {
                                  if (!await callPhone(visit.patientPhone)) app.showToast(t.providerTCall);
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(14)),
                                  child: const Icon(Icons.call_outlined, color: KColors.teal, size: 17),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Container(
                              padding: const EdgeInsets.only(top: 14),
                              decoration: const BoxDecoration(border: Border(top: BorderSide(color: KColors.cardBorderSoft))),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final row in rows) ...[
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(width: 96, child: Text(row.$1, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: KColors.mutedFaint))),
                                        Expanded(child: Text(row.$2, style: TextStyle(fontSize: 13.5, fontWeight: row.$3, color: row.$4, height: 1.6))),
                                      ],
                                    ),
                                    const SizedBox(height: 11),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (visit.addressLat != null && visit.addressLng != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(19),
                        child: SizedBox(
                          height: 170,
                          child: KhutwaMap(
                            center: LatLng(visit.addressLat!, visit.addressLng!),
                            zoom: 15,
                            layers: [
                              MarkerLayer(markers: [
                                Marker(
                                  point: LatLng(visit.addressLat!, visit.addressLng!),
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.topCenter,
                                  child: const Icon(Icons.location_on, size: 40, color: KColors.orange),
                                ),
                              ]),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                    ],
                    Text(t.providerPatientNote, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 11),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(color: KColors.orangeTint, borderRadius: BorderRadius.circular(19), border: Border.all(color: KColors.orangeBorder)),
                      child: Text(_orDash(arabic ? visit.noteAr : visit.noteEn),
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w300, color: Color(0xFF7A3A17), height: 1.8)),
                    ),
                    const SizedBox(height: 22),
                    Text(t.providerAttachments, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 11),
                    if (visit.files.isEmpty)
                      Text(t.providerNoAttachments, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                    for (final f in visit.files) ...[
                      InkWell(
                        onTap: () => app.showToast(t.providerTFile),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: KColors.cardBorder)),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: f.isImage ? KColors.orangeTint : KColors.tealTint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(arabic ? f.kindAr : f.kindEn,
                                    style: TextStyle(color: f.isImage ? KColors.orange : KColors.teal, fontSize: 11.5, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(arabic ? f.titleAr : f.titleEn, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 3),
                                    Text(arabic ? f.metaAr : f.metaEn, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(
                children: [
                  PrimaryButton(
                    label: visit.hasArrived
                        ? t.providerStartSession
                        : visit.isEnRoute
                            ? t.providerArrived
                            : (arabic ? 'انطلقت للزيارة' : "I'm on my way"),
                    background: visit.hasArrived ? KColors.teal : KColors.orange,
                    onPressed: visit.appointmentId.isEmpty || visit.status == VisitStatus.done
                        ? null
                        : () async {
                            if (visit.hasArrived) {
                              if (await app.startSessionTimer() && context.mounted) {
                                context.push('/provider/session');
                              }
                            } else if (visit.isEnRoute) {
                              if (await app.markArrived()) app.showToast(t.providerTArrived);
                            } else if (await app.setOut()) {
                              app.showToast(arabic ? 'تم إبلاغ المريض — موقعك يظهر له حتى الوصول' : 'Patient notified — they can follow you until you arrive');
                            }
                          },
                  ),
                  if (visit.isEnRoute && app.sharingLocation) ...[
                    const SizedBox(height: 6),
                    Text(arabic ? 'تتم مشاركة موقعك مع المريض' : 'Sharing your location with the patient',
                        style: const TextStyle(fontSize: 11.5, color: KColors.muted)),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: OutlinedButton(
                        onPressed: () async {
                          final ok = await openDirections(
                            lat: visit.addressLat,
                            lng: visit.addressLng,
                            address: arabic ? '${visit.areaAr} ${visit.addressAr}' : '${visit.areaEn} ${visit.addressEn}',
                          );
                          if (!ok) app.showToast(arabic ? 'لا يوجد عنوان للملاحة' : 'No address to navigate to');
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF4F6663),
                          side: const BorderSide(color: KColors.cardBorder),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(t.providerNavigate, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: OutlinedButton(
                        onPressed: visit.hasArrived || visit.status == VisitStatus.done
                            ? null
                            : () => showRescheduleSheet(
                                  context,
                                  appointmentId: visit.appointmentId,
                                  therapistId: app.userId ?? '',
                                  durationMinutes: visit.durationMinutes,
                                  current: visit.scheduledAt,
                                ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF4F6663),
                          side: const BorderSide(color: KColors.cardBorder),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(t.providerReschedule, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      )),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fee + transport (+ any late-cancellation fee the patient still owes).
String _collectLine(AppLocalizations t, Visit v, bool arabic) {
  final parts = [
    t.providerMoneyJod(v.fee),
    if (v.transportFee > 0) '${t.providerMoneyJod(v.transportFee)} ${arabic ? "مواصلات" : "transport"}',
    if (v.carriedLateFees > 0) '${t.providerMoneyJod(v.carriedLateFees)} ${arabic ? "رسم إلغاء سابق" : "earlier late-cancel fee"}',
  ];
  final total = t.providerMoneyJod(v.amountToCollect);
  return parts.length == 1 ? total : '$total (${parts.join(' + ')})';
}

String _orDash(String s) => s.trim().isEmpty ? '—' : s;

String _address(Visit v, bool arabic) {
  final title = arabic ? v.areaAr : v.areaEn;
  final detail = arabic ? v.addressAr : v.addressEn;
  if (title.isEmpty) return _orDash(detail);
  if (detail.isEmpty) return title;
  return '$title — $detail';
}

class _BackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: KColors.cardBorder)),
        child: const Icon(Icons.arrow_back, size: 19),
      ),
    );
  }
}
