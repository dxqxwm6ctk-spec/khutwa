import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../core/links.dart';
import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../models/chat_message.dart';
import '../../models/visit.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/attachments.dart';
import '../../widgets/booking_sheets.dart';
import '../../widgets/k_ui.dart';
import '../../widgets/no_visit_open.dart';
import '../../widgets/khutwa_map.dart';

/// 21 Visit details (therapist): the patient with call and chat, detail
/// rows (condition, note, type, fee breakdown, cash payment), a mini map
/// with directions, attachments, and a sticky bar with reschedule and the
/// stage button. 21b: "I'm on my way" (shares location) → "I've arrived" →
/// "Start session"; while on the way the map offers Google Maps and Waze.
/// Pushed at `/provider/visit`, reading AppState.currentVisit.
class ProviderVisitScreen extends StatefulWidget {
  const ProviderVisitScreen({super.key});

  @override
  State<ProviderVisitScreen> createState() => _ProviderVisitScreenState();
}

class _ProviderVisitScreenState extends State<ProviderVisitScreen> {
  bool _busy = false;

  Future<void> _stage(AppState app, Visit v, AppLocalizations t) async {
    setState(() => _busy = true);
    try {
      if (v.inSession) {
        context.push('/provider/session');
      } else if (v.hasArrived) {
        if (await app.startSessionTimer() && mounted) context.push('/provider/session');
      } else if (v.isEnRoute) {
        if (await app.markArrived()) app.showToast(t.providerTArrived);
      } else if (await app.setOut()) {
        app.showToast(t.onWayToast);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    if (app.currentVisit.appointmentId.isEmpty) return const NoVisitOpen();
    final k = context.k;
    final v = app.currentVisit;
    final ar = app.isArabic;
    final done = v.rawStatus == 'DONE';
    final at = v.scheduledAt;
    final online = v.online;
    final point = v.addressLat != null && v.addressLng != null ? LatLng(v.addressLat!, v.addressLng!) : null;
    final address = [ar ? v.areaAr : v.areaEn, ar ? v.addressAr : v.addressEn].where((s) => s.isNotEmpty).join('، ');

    final stage = visitStageFromBackend(v.rawStatus);
    final (IconData stageIcon, String stageLabel) = v.inSession
        ? (TablerIcons.player_play, t.continueSession)
        : v.hasArrived
            ? (TablerIcons.player_play, t.startSession)
            : v.isEnRoute
                ? (TablerIcons.map_pin, t.iArrived)
                : (TablerIcons.car, t.imOnMyWay);

    final feeParts = [
      t.feeBreakdown('${v.fee}'),
      if (v.transportFee > 0) t.feeTransport('${v.transportFee}'),
      if (v.carriedLateFees > 0) t.feeLate('${v.carriedLateFees}'),
    ];

    return Scaffold(
      appBar: KTopBar(
        title: at == null ? t.providerVisitDetails : t.visitAt(clockTime(at, ar)),
        onBack: () => context.pop(),
        actions: [Padding(padding: const EdgeInsetsDirectional.only(end: 12), child: KStatusChip(stage: stage))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
        children: [
          KCard(
            child: Row(
              children: [
                KAvatar(initials: ar ? v.initialsAr : v.initialsEn),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ar ? v.nameAr : v.nameEn, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                      if ((ar ? v.areaAr : v.areaEn).isNotEmpty) Text(ar ? v.areaAr : v.areaEn, style: TextStyle(fontSize: 14, color: k.ink2)),
                    ],
                  ),
                ),
                if (v.patientPhone.isNotEmpty) ...[
                  KIconButton(
                    icon: TablerIcons.phone,
                    tooltip: t.callTherapist,
                    borderColor: k.lineStrong,
                    onPressed: () async {
                      if (!await callPhone(v.patientPhone)) app.showToast(t.providerTCall);
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                if (v.patientId.isNotEmpty && !done)
                  Tooltip(
                    message: t.chat,
                    child: Material(
                      color: k.accentSoft,
                      borderRadius: BorderRadius.circular(KRadius.md),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(KRadius.md),
                        onTap: () {
                          app.openChat(ChatPartner(
                            id: v.patientId,
                            name: Bi(v.nameAr, v.nameEn),
                            initials: Bi(v.initialsAr, v.initialsEn),
                          ));
                          context.push('/chat');
                        },
                        child: SizedBox.square(dimension: 44, child: Icon(TablerIcons.message_circle, size: 22, color: k.accentStrong)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _Row(label: t.rowCondition, value: ar ? v.conditionAr : v.conditionEn, bold: true),
          if ((ar ? v.noteAr : v.noteEn).trim().isNotEmpty) _Row(label: t.rowNote, value: ar ? v.noteAr : v.noteEn),
          _Row(
            label: t.rowType,
            value: '${online ? t.onlineSession : t.homeVisit} · ${t.minutesShort(v.durationMinutes)}',
            bold: true,
          ),
          _Row(
            label: t.rowFee,
            value: '${money(v.amountToCollect)} ${currency(ar)}',
            caption: feeParts.length > 1 ? feeParts.join(' + ') : null,
            bold: true,
          ),
          _Row(
            label: t.rowPayment,
            last: true,
            child: Row(
              children: [
                Icon(TablerIcons.cash, size: 18, color: k.ink),
                const SizedBox(width: 6),
                Text(t.cashFromPatient, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.ink)),
              ],
            ),
          ),
          if (point != null) ...[
            const SizedBox(height: 16),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.lg), border: Border.all(color: k.line)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: v.isEnRoute ? 200 : 150,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: KhutwaMap(
                            center: point,
                            zoom: 15,
                            interactive: false,
                            layers: [
                              MarkerLayer(markers: [
                                Marker(
                                  point: point,
                                  width: 32,
                                  height: 32,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: k.ink,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: k.surface, width: 2),
                                    ),
                                    child: Icon(TablerIcons.home, size: 16, color: k.bg),
                                  ),
                                ),
                              ]),
                            ],
                          ),
                        ),
                        if (v.isEnRoute)
                          Positioned(
                            left: 12,
                            right: 12,
                            bottom: 12,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _NavButton(
                                    icon: TablerIcons.map_pin,
                                    label: 'Google Maps',
                                    onTap: () => openDirections(lat: point.latitude, lng: point.longitude),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _NavButton(
                                    icon: TablerIcons.navigation,
                                    label: 'Waze',
                                    onTap: () => openWaze(lat: point.latitude, lng: point.longitude),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!v.isEnRoute)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(child: Text(address, style: TextStyle(fontSize: 14, color: k.ink, height: 1.5))),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(minimumSize: const Size(44, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                            onPressed: () async {
                              final ok = await openDirections(lat: point.latitude, lng: point.longitude, address: address);
                              if (!ok) app.showToast(t.noAddressNav);
                            },
                            icon: const Icon(TablerIcons.navigation, size: 18),
                            label: Text(t.navigate),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (v.isEnRoute && app.sharingLocation) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: k.surfaceSunken, borderRadius: BorderRadius.circular(KRadius.md)),
              child: Row(
                children: [
                  Icon(TablerIcons.access_point, size: 20, color: k.ink2),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t.sharingNote, style: TextStyle(fontSize: 14, color: k.ink, height: 1.5))),
                ],
              ),
            ),
          ],
          // The patient's reports, plus the therapist's own (a visit report).
          if (v.appointmentId.isNotEmpty) ...[
            const SizedBox(height: 16),
            _Row(label: t.attachments, last: true, child: AttachmentList(appointmentId: v.appointmentId, files: v.files, canUpload: true)),
          ],
        ],
      ),
      bottomNavigationBar: done || v.appointmentId.isEmpty
          ? null
          : Container(
              decoration: BoxDecoration(color: k.surface, border: Border(top: BorderSide(color: k.line))),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 0),
                  child: Row(
                    children: [
                      if (!v.hasArrived && !v.isEnRoute) ...[
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                            onPressed: () => showRescheduleSheet(
                              context,
                              appointmentId: v.appointmentId,
                              therapistId: app.userId ?? '',
                              durationMinutes: v.durationMinutes,
                              current: v.scheduledAt,
                              otherName: ar ? v.nameAr : v.nameEn,
                            ),
                            child: Text(t.reschedule),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        flex: 2,
                        child: KPrimaryButton(
                          label: stageLabel,
                          icon: stageIcon,
                          loading: _busy,
                          onPressed: () => _stage(app, v, t),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, this.value, this.caption, this.child, this.bold = false, this.last = false});

  final String label;
  final String? value;
  final String? caption;
  final Widget? child;
  final bool bold;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: k.line))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 84, child: Text(label, style: TextStyle(fontSize: 14, color: k.ink2))),
          const SizedBox(width: 8),
          Expanded(
            child: child ??
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value ?? '', style: TextStyle(fontSize: 15, fontWeight: bold ? FontWeight.w600 : FontWeight.w400, color: k.ink, height: 1.5)),
                    if (caption != null) Text(caption!, style: TextStyle(fontSize: 13, color: k.ink2)),
                  ],
                ),
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.md), boxShadow: KShadow.e1),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(KRadius.md),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: k.ink),
                const SizedBox(width: 6),
                Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
