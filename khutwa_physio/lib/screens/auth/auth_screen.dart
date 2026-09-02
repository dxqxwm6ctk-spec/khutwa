import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

enum _Step { phone, otp }

/// Phone entry (custom numeric keypad) then a 4-cell OTP step, matching the
/// source design's PIN-pad flow.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  _Step step = _Step.phone;
  String phone = '';
  String otp = '';
  bool otpError = false;
  int resend = 59;

  void _tapKey(String k) {
    setState(() {
      if (step == _Step.phone) {
        if (k == 'del') {
          if (phone.isNotEmpty) phone = phone.substring(0, phone.length - 1);
        } else if (phone.length < 9) {
          phone += k;
        }
        return;
      }
      if (k == 'del') {
        if (otp.isNotEmpty) otp = otp.substring(0, otp.length - 1);
        otpError = false;
      } else if (otp.length < 4) {
        otp += k;
        otpError = false;
      }
    });
  }

  void _next() {
    final app = pv.Provider.of<AppState>(context, listen: false);
    if (step == _Step.phone) {
      if (phone.length == 9) {
        app.setPhoneDigits(phone);
        setState(() => step = _Step.otp);
      }
      return;
    }
    if (otp.length < 4) {
      setState(() => otpError = true);
      return;
    }
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isAr = pv.Provider.of<AppState>(context).isArabic;
    final isPhone = step == _Step.phone;
    final canGo = isPhone ? phone.length == 9 : otp.length == 4;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isAr ? Icons.arrow_forward : Icons.arrow_back),
          onPressed: () => step == _Step.otp ? setState(() => step = _Step.phone) : context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 0, 26, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isPhone ? t.phoneEntryTitle : t.otpTitle,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: KColors.ink),
              ),
              const SizedBox(height: 10),
              Text(
                isPhone ? t.phoneEntrySubtitle : t.otpSubtitle,
                style: const TextStyle(fontSize: 15, color: KColors.muted, height: 1.6),
              ),
              const SizedBox(height: 22),
              if (isPhone) _PhoneField(phone: phone) else _OtpRow(otp: otp, error: otpError),
              if (!isPhone) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      otpError ? t.wrongCode : '',
                      style: const TextStyle(fontSize: 13, color: KColors.error),
                    ),
                    Text(
                      resend > 0 ? t.resendIn(resend) : t.resendCode,
                      style: const TextStyle(fontSize: 13, color: KColors.muted),
                    ),
                  ],
                ),
              ],
              const Spacer(),
              _Keypad(onTap: _tapKey),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: canGo ? KColors.teal : KColors.disabled,
                ),
                onPressed: canGo ? _next : null,
                child: Text(isPhone ? t.sendCode : t.confirm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneField extends StatelessWidget {
  const _PhoneField({required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KColors.teal, width: 1.5),
      ),
      child: Row(
        children: [
          const Text('+962', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: KColors.muted)),
          Container(width: 1, height: 24, color: KColors.cardBorder, margin: const EdgeInsets.symmetric(horizontal: 14)),
          Expanded(
            child: Text(
              phone.isEmpty ? '79 000 0000' : phone,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                letterSpacing: 2,
                color: phone.isEmpty ? KColors.dashedBorder : KColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpRow extends StatelessWidget {
  const _OtpRow({required this.otp, required this.error});

  final String otp;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(4, (i) {
          final filled = i < otp.length;
          final active = i == otp.length;
          return Container(
            width: 60,
            height: 72,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: error ? KColors.error : (active ? KColors.teal : KColors.cardBorder),
                width: 1.5,
              ),
            ),
            child: Text(
              filled ? otp[i] : '',
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: KColors.ink),
            ),
          );
        }),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onTap});

  final ValueChanged<String> onTap;

  static const _keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'del'];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.7,
      children: _keys.map((k) {
        if (k.isEmpty) return const SizedBox.shrink();
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onTap(k),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: KColors.cardBorder),
              ),
              alignment: Alignment.center,
              child: k == 'del'
                  ? const Icon(Icons.backspace_outlined, size: 20, color: KColors.ink)
                  : Text(k, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: KColors.ink)),
            ),
          ),
        );
      }).toList(),
    );
  }
}

