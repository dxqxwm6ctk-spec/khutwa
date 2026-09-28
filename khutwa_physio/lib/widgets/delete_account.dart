import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import 'k_ui.dart';

/// Asks for confirmation, deletes the account on the server and returns to
/// the welcome screen. Stays put (the server's reason is shown as a toast)
/// when deletion is refused, e.g. while a booking is still active.
Future<void> confirmAndDeleteAccount(BuildContext context) async {
  final t = AppLocalizations.of(context)!;
  final k = context.k;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(t.deleteAccountTitle),
      content: Text(t.deleteAccountBody),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.cancel)),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: k.error),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(t.deleteAccountConfirm),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final app = pv.Provider.of<AppState>(context, listen: false);
  if (!await app.deleteAccount() || !context.mounted) return;
  showKToast(context, t.deleteAccountDone);
  context.go('/welcome');
}
