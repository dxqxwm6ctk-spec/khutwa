import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart' as pv;

import '../core/api_client.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import 'k_ui.dart';

enum PhoneVerifyReason { booking, application }

/// Accounts created with Google have no phone number until they need one.
/// Call before booking or submitting a therapist application: returns true
/// straight away when the number is already verified, otherwise asks for it
/// (number → OTP) in a bottom sheet and returns whether it got verified.
Future<bool> ensurePhoneVerified(BuildContext context, PhoneVerifyReason reason) async {
  final app = pv.Provider.of<AppState>(context, listen: false);
  if (app.phoneVerified) return true;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PhoneVerifySheet(reason: reason),
  );
  return ok == true;
}

class _PhoneVerifySheet extends StatefulWidget {
  const _PhoneVerifySheet({required this.reason});

  final PhoneVerifyReason reason;

  @override
  State<_PhoneVerifySheet> createState() => _PhoneVerifySheetState();
}

class _PhoneVerifySheetState extends State<_PhoneVerifySheet> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;
  String? _devCode;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  String _messageFor(Object e, AppLocalizations t) =>
      e is ApiException && e.body?['code'] == 'PHONE_TAKEN' ? t.phoneTaken : describeError(e);

  Future<void> _send() async {
    final t = AppLocalizations.of(context)!;
    final digits = _phone.text.trim();
    if (digits.length != 9 || !digits.startsWith('7')) {
      setState(() => _error = t.phoneInvalid);
      return;
    }
    final app = pv.Provider.of<AppState>(context, listen: false);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      _devCode = await app.requestPhoneLink('0$digits');
      if (mounted) setState(() => _codeSent = true);
    } catch (e) {
      if (mounted) setState(() => _error = _messageFor(e, t));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    final t = AppLocalizations.of(context)!;
    if (_code.text.length != 6) {
      setState(() => _error = t.wrongCode);
      return;
    }
    final app = pv.Provider.of<AppState>(context, listen: false);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await app.verifyPhoneLink('0${_phone.text.trim()}', _code.text);
      if (!mounted) return;
      showKToast(context, t.phoneVerifiedToast);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = _messageFor(e, t));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(KSpace.screen, 0, KSpace.screen, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.verifyPhoneTitle, style: text.titleLarge),
            const SizedBox(height: 8),
            Text(
              widget.reason == PhoneVerifyReason.booking ? t.verifyPhoneBodyBooking : t.verifyPhoneBodyApply,
              style: text.bodyMedium?.copyWith(color: k.ink2),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _phone,
              enabled: !_codeSent && !_busy,
              autofocus: true,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)],
              decoration: InputDecoration(labelText: t.phoneLabel, prefixText: '+962 ', hintText: '7X XXX XXXX'),
            ),
            if (_codeSent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _code,
                enabled: !_busy,
                autofocus: true,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                decoration: InputDecoration(labelText: t.otpTitle),
                onSubmitted: (_) => _verify(),
              ),
              if (_devCode != null) ...[
                const SizedBox(height: 6),
                Text('Dev code: $_devCode', style: TextStyle(fontSize: 13, color: k.ink3)),
              ],
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: TextStyle(fontSize: 13, color: k.error)),
            ],
            const SizedBox(height: 20),
            KPrimaryButton(
              label: _codeSent ? t.verifyCode : t.sendCode,
              loading: _busy,
              onPressed: _codeSent ? _verify : _send,
            ),
          ],
        ),
      ),
    );
  }
}
