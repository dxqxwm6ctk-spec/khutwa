import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

class ConfirmScreen extends StatelessWidget {
  const ConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final p = app.selectedProviderDetail;
    final appointmentId = app.lastCreatedAppointment?['id'] as String?;

    if (p == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(color: KColors.teal, borderRadius: BorderRadius.circular(30)),
                      child: const Icon(Icons.check_rounded, color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: 20),
                    Text(app.lastCreatedAppointment?['status'] == 'PENDING' ? (lang == 'ar' ? 'تم إرسال طلب الحجز' : 'Booking request sent') : t.bookingConfirmed,
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    Text(t.bookingConfirmedSubtitle,
                        style: const TextStyle(fontSize: 14.5, color: KColors.muted, height: 1.7), textAlign: TextAlign.center),
                    const SizedBox(height: 22),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: KColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(t.reference, style: const TextStyle(fontSize: 12.5, color: KColors.mutedFaint)),
                              Text(
                                appointmentId != null && appointmentId.length >= 8
                                    ? appointmentId.substring(0, 8).toUpperCase()
                                    : '—',
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                              ),
                            ],
                          ),
                          const Divider(height: 26),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: KColors.tealTint,
                                child: Text(p.initials.pick(lang), style: const TextStyle(color: KColors.teal, fontWeight: FontWeight.w700, fontSize: 13)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(p.name.pick(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5))),
                            ],
                          ),
                          const Divider(height: 26),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(t.total, style: const TextStyle(fontSize: 12.5, color: KColors.mutedFaint)),
                              Text('${app.lastBookingTotal} ${lang == "ar" ? "د.أ" : "JOD"}',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: KColors.teal)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (appointmentId != null) app.openTracking(appointmentId, app.selectedProviderId);
                  context.push('/track');
                },
                child: Text(t.trackSession),
              ),
              const SizedBox(height: 11),
              OutlinedButton(
                onPressed: () => context.go('/home'),
                child: Text(t.backToHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
