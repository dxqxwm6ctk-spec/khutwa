import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/api_client.dart';
import '../../core/social_auth.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

enum _Step { choose, phone, otp }

/// Digits in a verification code. Must match the backend, which generates
/// `crypto.randomInt(100000, 1000000)` — always six digits.
const _otpLength = 6;

/// A Jordanian mobile number without the leading zero: 9 digits from 7.
bool _validJordanMobile(String digits) => digits.length == 9 && digits.startsWith('7');

/// `795550142` → `79 555 0142`.
String _groupPhone(String digits) {
  final b = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i == 2 || i == 5) b.write(' ');
    b.write(digits[i]);
  }
  return b.toString();
}

/// 02a phone, then 02b code. [roleHint] comes from RoleScreen and is sent to
/// the backend's otp/verify call (honored only for a brand-new phone number).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.roleHint});

  final UserRole roleHint;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _phone = TextEditingController();
  final _otp = TextEditingController();
  final _phoneFocus = FocusNode();
  final _otpFocus = FocusNode();

  _Step step = _Step.choose;
  bool phoneError = false;
  bool otpError = false;
  bool submitting = false;
  /// 'google' or 'apple' while that sign-in is in flight.
  String? socialLoading;
  String? devCode;
  int resend = 59;
  Timer? _resendTimer;

  String get _digits => _phone.text.replaceAll(' ', '');

  @override
  void initState() {
    super.initState();
    _phone.addListener(() => setState(() => phoneError = false));
    _otp.addListener(() => setState(() => otpError = false));
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _phone.dispose();
    _otp.dispose();
    _phoneFocus.dispose();
    _otpFocus.dispose();
    super.dispose();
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

  void _showError(Object e) {
    if (!mounted) return;
    final t = AppLocalizations.of(context)!;
    // The backend rejects OTP verify with this code when the phone is
    // already registered under the other role — give the specific "switch
    // your choice" message instead of the generic error text.
    final message = e is String
        ? e
        : e is ApiException && e.body?['code'] == 'ROLE_MISMATCH'
            ? (widget.roleHint == UserRole.patient ? t.roleMismatchPatient : t.roleMismatchTherapist)
            : describeError(e);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendCode() async {
    final app = pv.Provider.of<AppState>(context, listen: false);
    if (!_validJordanMobile(_digits)) {
      setState(() => phoneError = true);
      return;
    }
    if (submitting) return;
    setState(() => submitting = true);
    try {
      devCode = await app.requestOtp('0$_digits');
      if (!mounted) return;
      setState(() => step = _Step.otp);
      _otp.clear();
      _startResendCountdown();
      _otpFocus.requestFocus();
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<void> _verify() async {
    final app = pv.Provider.of<AppState>(context, listen: false);
    if (_otp.text.length < _otpLength) {
      setState(() => otpError = true);
      return;
    }
    if (submitting) return;
    setState(() => submitting = true);
    try {
      await app.verifyOtpAndLogin('0$_digits', _otp.text, roleHint: widget.roleHint);
      if (!mounted) return;
      context.go(app.isTherapist ? '/provider/today' : '/home');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        otpError = true;
        submitting = false;
      });
      _showError(e);
      return;
    }
    if (mounted) setState(() => submitting = false);
  }

  Future<void> _social(String provider) async {
    final app = pv.Provider.of<AppState>(context, listen: false);
    if (socialLoading != null) return;
    setState(() => socialLoading = provider);
    try {
      final signedIn = provider == 'apple'
          ? await app.signInWithApple(roleHint: widget.roleHint)
          : await app.signInWithGoogle(roleHint: widget.roleHint);
      if (!mounted || !signedIn) return;
      context.go(app.isTherapist ? '/provider/today' : '/home');
    } catch (e) {
      if (!mounted) return;
      final t = AppLocalizations.of(context)!;
      _showError(e is ApiException ? e : (provider == 'apple' ? t.appleSignInFailed : t.googleSignInFailed));
    } finally {
      if (mounted) setState(() => socialLoading = null);
    }
  }

  void _back() {
    // /role navigates here with `go`, so there is no route to pop back to —
    // step back through code → phone → sign-in choice, then out to the role picker.
    switch (step) {
      case _Step.otp:
        setState(() => step = _Step.phone);
      case _Step.phone:
        setState(() => step = _Step.choose);
      case _Step.choose:
        context.go('/role');
    }
  }

  Widget _chooseBody(AppLocalizations t, KhutwaColors k, TextTheme text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              Text(t.signInTitle, style: text.headlineSmall?.copyWith(fontSize: 28)),
              const SizedBox(height: 8),
              Text(
                widget.roleHint == UserRole.therapist ? t.signInSubtitleTherapist : t.signInSubtitlePatient,
                style: text.bodyLarge?.copyWith(color: k.ink2),
              ),
              const SizedBox(height: 32),
              if (SocialAuth.appleAvailable) ...[
                _AppleButton(
                  label: t.continueWithApple,
                  loading: socialLoading == 'apple',
                  onPressed: () => _social('apple'),
                ),
                const SizedBox(height: 12),
              ],
              KPrimaryButton(
                label: t.continueWithGoogle,
                icon: TablerIcons.brand_google_filled,
                loading: socialLoading == 'google',
                onPressed: () => _social('google'),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: Divider(color: k.line)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(t.orDivider, style: TextStyle(fontSize: 13, color: k.ink3)),
                  ),
                  Expanded(child: Divider(color: k.line)),
                ],
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: socialLoading != null ? null : () => setState(() => step = _Step.phone),
                icon: const Icon(TablerIcons.phone, size: 20),
                label: Text(t.continueWithPhone),
              ),
            ],
          ),
        ),
        _TermsLine(t: t),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final text = Theme.of(context).textTheme;
    final isPhone = step == _Step.phone;

    if (step == _Step.choose) {
      return Scaffold(
        appBar: KTopBar(onBack: _back),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(KSpace.screen, 16, KSpace.screen, 16),
            child: _chooseBody(t, k, text),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: KTopBar(onBack: _back),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 16, KSpace.screen, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Text(isPhone ? t.phoneEntryTitle : t.otpTitle, style: text.headlineSmall?.copyWith(fontSize: 28)),
                    const SizedBox(height: 8),
                    if (isPhone)
                      Text(t.phoneEntrySubtitle, style: text.bodyLarge?.copyWith(color: k.ink2))
                    else
                      _SentTo(phone: _groupPhone(_digits), onEdit: _back),
                    const SizedBox(height: 28),
                    if (isPhone) ..._phoneStep(t, k) else ..._otpStep(t, k),
                  ],
                ),
              ),
              KPrimaryButton(
                label: isPhone ? t.sendCode : t.verifyCode,
                loading: submitting,
                onPressed: isPhone ? _sendCode : _verify,
              ),
              if (isPhone) ...[
                const SizedBox(height: 12),
                _TermsLine(t: t),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _phoneStep(AppLocalizations t, KhutwaColors k) => [
        Text(t.phoneLabel, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink)),
        const SizedBox(height: 8),
        _PhoneField(controller: _phone, focusNode: _phoneFocus, error: phoneError, onSubmitted: _sendCode),
        const SizedBox(height: 8),
        if (phoneError)
          _FieldError(message: t.phoneInvalid)
        else
          Text(t.phoneHint, style: TextStyle(fontSize: 13, color: k.ink2)),
      ];

  List<Widget> _otpStep(AppLocalizations t, KhutwaColors k) {
    final m = resend ~/ 60, s = resend % 60;
    return [
      _OtpBoxes(controller: _otp, focusNode: _otpFocus, error: otpError, onCompleted: _verify),
      if (otpError) ...[
        const SizedBox(height: 10),
        _FieldError(message: t.wrongCode),
      ],
      const SizedBox(height: 20),
      Row(
        children: [
          Icon(TablerIcons.clock, size: 18, color: k.ink2),
          const SizedBox(width: 8),
          if (resend > 0)
            Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 14, color: k.ink2),
                children: [
                  TextSpan(text: t.resendIn('')),
                  TextSpan(
                    text: '$m:${s.toString().padLeft(2, '0')}',
                    style: TextStyle(fontWeight: FontWeight.w600, color: k.ink, fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ],
              ),
            )
          else
            TextButton(
              onPressed: submitting ? null : _sendCode,
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 36)),
              child: Text(t.resendCode),
            ),
        ],
      ),
      if (devCode != null) ...[
        const SizedBox(height: 8),
        Text('Dev code: $devCode', style: TextStyle(fontSize: 13, color: k.ink3)),
      ],
    ];
  }
}

/// Apple's standard sign-in button: black on light, white on dark, with the
/// Apple logo — as prominent as the other sign-in options, per Apple's rules.
class _AppleButton extends StatelessWidget {
  const _AppleButton({required this.label, required this.loading, required this.onPressed});

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? Colors.black : Colors.white;
    return FilledButton(
      style: FilledButton.styleFrom(backgroundColor: dark ? Colors.white : Colors.black, foregroundColor: fg),
      onPressed: loading ? () {} : onPressed,
      child: loading
          ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [const Icon(TablerIcons.brand_apple_filled, size: 20), const SizedBox(width: 8), Flexible(child: Text(label))],
            ),
    );
  }
}

class _SentTo extends StatelessWidget {
  const _SentTo({required this.phone, required this.onEdit});

  final String phone;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('${t.otpSubtitle} ', style: TextStyle(fontSize: 17, color: k.ink2)),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text('+962 $phone', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: k.ink)),
        ),
        Text(' · ', style: TextStyle(fontSize: 17, color: k.ink2)),
        GestureDetector(
          onTap: onEdit,
          child: Text(t.editPhone, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: k.accent)),
        ),
      ],
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(top: 2), child: Icon(TablerIcons.alert_circle, size: 16, color: k.error)),
        const SizedBox(width: 6),
        Expanded(child: Text(message, style: TextStyle(fontSize: 14, color: k.error, height: 1.5))),
      ],
    );
  }
}

/// The phone field: always LTR, a `+962` segment with a divider, and the
/// digits grouped as `79 555 0142`.
class _PhoneField extends StatelessWidget {
  const _PhoneField({required this.controller, required this.focusNode, required this.error, required this.onSubmitted});

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool error;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, _) {
        final focused = focusNode.hasFocus;
        final borderColor = error ? k.error : (focused ? k.accent : k.lineStrong);
        return Directionality(
          textDirection: TextDirection.ltr,
          child: AnimatedContainer(
            duration: KMotion.state,
            height: 56,
            decoration: BoxDecoration(
              color: k.surface,
              borderRadius: BorderRadius.circular(KRadius.md),
              border: Border.all(color: borderColor, width: error || focused ? 1.5 : 1),
              boxShadow: focused && !error ? [BoxShadow(color: k.accentSoft, spreadRadius: 3)] : null,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 68,
                  child: Center(child: Text('+962', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: k.ink2))),
                ),
                Container(width: 1, color: k.line),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: true,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.telephoneNumberNational],
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10), _JordanPhoneFormatter()],
                    onSubmitted: (_) => onSubmitted(),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: k.ink, letterSpacing: .5),
                    decoration: InputDecoration(
                      hintText: '79 000 0000',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Drops a leading 0 (people often type 079…), caps at 9 digits and groups
/// them as `79 555 0142`.
class _JordanPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) digits = digits.substring(1);
    if (digits.length > 9) digits = digits.substring(0, 9);
    final grouped = _groupPhone(digits);
    return TextEditingValue(text: grouped, selection: TextSelection.collapsed(offset: grouped.length));
  }
}

/// Six equal boxes, laid out LTR, fed by one hidden field so paste and SMS
/// autofill work. In the error state every box turns `error`.
class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({required this.controller, required this.focusNode, required this.error, required this.onCompleted});

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool error;
  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 60,
        child: Stack(
          children: [
            ListenableBuilder(
              listenable: Listenable.merge([controller, focusNode]),
              builder: (context, _) {
                final code = controller.text;
                return Row(
                  children: List.generate(_otpLength, (i) {
                    final active = focusNode.hasFocus && i == code.length.clamp(0, _otpLength - 1);
                    final color = error ? k.error : (active ? k.accent : k.lineStrong);
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.only(left: i == 0 ? 0 : 5, right: i == _otpLength - 1 ? 0 : 5),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: k.surface,
                          borderRadius: BorderRadius.circular(KRadius.md),
                          border: Border.all(color: color, width: error || active ? 1.5 : 1),
                        ),
                        child: Text(
                          i < code.length ? code[i] : '',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: k.ink),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  showCursor: false,
                  enableInteractiveSelection: false,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(_otpLength)],
                  onChanged: (v) {
                    if (v.length == _otpLength) onCompleted();
                  },
                  decoration: const InputDecoration(border: InputBorder.none, filled: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TermsLine extends StatelessWidget {
  const _TermsLine({required this.t});

  final AppLocalizations t;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final link = TextStyle(color: k.ink, decoration: TextDecoration.underline, decorationColor: k.ink);
    return Text.rich(
      TextSpan(
        style: TextStyle(fontSize: 13, color: k.ink2, height: 1.5),
        children: [
          TextSpan(text: t.termsPrefix),
          TextSpan(text: t.termsLink, style: link),
          TextSpan(text: t.termsAnd),
          TextSpan(text: t.privacyLink, style: link),
          const TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
