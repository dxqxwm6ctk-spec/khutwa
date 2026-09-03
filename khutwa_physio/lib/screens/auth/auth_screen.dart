import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

enum _Step { phone, otp }

/// Digits in a verification code. Must match the backend, which generates
/// `crypto.randomInt(100000, 1000000)` — always six digits.
const _otpLength = 6;

/// Phone entry (custom numeric keypad) then a [_otpLength]-cell OTP step,
/// matching the source design's PIN-pad flow. [roleHint] comes from
/// RoleScreen and is sent to the backend's otp/verify call (honored only for
/// a brand-new phone number).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.roleHint});

  final UserRole roleHint;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  _Step step = _Step.phone;
  String phone = '';
  String otp = '';
  bool otpError = false;
  bool submitting = false;
  String? devCode;
  int resend = 59;
  Timer? _resendTimer;

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  void _tapKey(String k) {
    if (submitting) return;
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
      } else if (otp.length < _otpLength) {
        otp += k;
        otpError = false;
      }
    });
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();
    setState(() => resend = 59);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (resend <= 1) {
        timer.cancel();
        setState(() => resend = 0);
        return;
      }
      setState(() => resend--);
    });
  }

  Future<void> _next() async {
    final app = pv.Provider.of<AppState>(context, listen: false);
    if (step == _Step.phone) {
      if (phone.length != 9 || submitting) return;
      setState(() => submitting = true);
      try {
        devCode = await app.requestOtp('0$phone');
        setState(() => step = _Step.otp);
        _startResendCountdown();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(describeError(e))));
        }
      } finally {
        if (mounted) setState(() => submitting = false);
      }
      return;
    }
    if (otp.length < _otpLength || submitting) {
      if (otp.length < _otpLength) setState(() => otpError = true);
      return;
    }
    setState(() => submitting = true);
    try {
      await app.verifyOtpAndLogin('0$phone', otp, roleHint: widget.roleHint);
      if (!mounted) return;
      if (app.isTherapist) {
        context.go('/provider/today');
      } else {
        context.go('/home');
      }
    } catch (e) {
      setState(() {
        otpError = true;
        submitting = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(describeError(e))));
      }
      return;
    }
    if (mounted) setState(() => submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isAr = pv.Provider.of<AppState>(context).isArabic;
    final isPhone = step == _Step.phone;
    final canGo =
        (isPhone ? phone.length == 9 : otp.length == _otpLength) && !submitting;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isAr ? Icons.arrow_forward : Icons.arrow_back),
          // /role navigates here with `go`, so there is no route to pop back
          // to — step back to the phone entry, then out to the role picker.
          onPressed: () => step == _Step.otp
              ? setState(() => step = _Step.phone)
              : context.go('/role'),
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
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: KColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isPhone ? t.phoneEntrySubtitle : t.otpSubtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: KColors.muted,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 22),
              if (isPhone)
                _PhoneField(phone: phone)
              else
                _OtpRow(otp: otp, error: otpError),
              if (!isPhone) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      otpError
                          ? t.wrongCode
                          : (devCode != null ? 'Dev code: $devCode' : ''),
                      style: TextStyle(
                        fontSize: 13,
                        color: otpError ? KColors.error : KColors.muted,
                      ),
                    ),
                    GestureDetector(
                      onTap: resend > 0 ? null : _next,
                      child: Text(
                        resend > 0 ? t.resendIn(resend) : t.resendCode,
                        style: const TextStyle(
                          fontSize: 13,
                          color: KColors.muted,
                        ),
                      ),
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
                child: submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(isPhone ? t.sendCode : t.confirm),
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
          const Text(
            '+962',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: KColors.muted,
            ),
          ),
          Container(
            width: 1,
            height: 24,
            color: KColors.cardBorder,
            margin: const EdgeInsets.symmetric(horizontal: 14),
          ),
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
    // Six boxes have to share the row, so they flex rather than taking a
    // fixed width — at a fixed 60px they overflow narrow phones.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_otpLength, (i) {
          final filled = i < otp.length;
          final active = i == otp.length;
          return Expanded(
            child: Container(
              height: 72,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: error
                      ? KColors.error
                      : (active ? KColors.teal : KColors.cardBorder),
                  width: 1.5,
                ),
              ),
              child: Text(
                filled ? otp[i] : '',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: KColors.ink,
                ),
              ),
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

  static const _keys = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '',
    '0',
    'del',
  ];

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
                  ? const Icon(
                      Icons.backspace_outlined,
                      size: 20,
                      color: KColors.ink,
                    )
                  : Text(
                      k,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: KColors.ink,
                      ),
                    ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
