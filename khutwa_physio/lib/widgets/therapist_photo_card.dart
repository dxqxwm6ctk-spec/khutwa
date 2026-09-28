import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart' as pv;

import '../core/format.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import 'k_ui.dart';

/// The therapist's profile photo: what patients see now, whether a new one
/// is waiting for the Khutwa team's approval (or was turned down, and why),
/// the rules for a professional photo, and a button to send a new one.
class TherapistPhotoCard extends StatefulWidget {
  const TherapistPhotoCard({super.key});

  @override
  State<TherapistPhotoCard> createState() => _TherapistPhotoCardState();
}

class _TherapistPhotoCardState extends State<TherapistPhotoCard> {
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    pv.Provider.of<AppState>(context, listen: false).loadPhotoStatus();
  }

  Future<void> _pick() async {
    final t = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(TablerIcons.camera),
              title: Text(t.photoTake),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(TablerIcons.photo),
              title: Text(t.photoGallery),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    // Resized and re-encoded as JPEG on the device: a ~1080px photo is
    // plenty for an avatar and keeps uploads (and patients' data use) small.
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.front,
      );
    } catch (_) {
      if (mounted) showKToast(context, t.photoPickFailed);
      return;
    }
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.photoConfirmTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(child: Image.memory(bytes, width: 160, height: 160, fit: BoxFit.cover)),
            const SizedBox(height: 16),
            Text(t.photoGuidelines, style: TextStyle(fontSize: 13, height: 1.6, color: ctx.k.ink2)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.photoPickAnother)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(t.photoConfirmSend)),
        ],
      ),
    );
    if (send == false && mounted) return _pick();
    if (send != true || !mounted) return;
    setState(() => _uploading = true);
    final app = pv.Provider.of<AppState>(context, listen: false);
    final ok = await app.uploadPhoto(bytes, file.name);
    if (!mounted) return;
    setState(() => _uploading = false);
    if (ok) showKToast(context, t.photoSent);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final app = pv.Provider.of<AppState>(context);
    final pending = app.photoPending;
    final rejectNote = app.photoRejectNote;
    final live = app.myPhotoUrl;

    final (String status, Color color, IconData icon) = pending
        ? (t.photoStatusPending, k.warning, TablerIcons.clock)
        : rejectNote != null
            ? (t.photoStatusRejected, k.error, TablerIcons.alert_circle)
            : live != null
                ? (t.photoStatusLive, k.accentStrong, TablerIcons.circle_check)
                : (t.photoStatusNone, k.ink2, TablerIcons.user_circle);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: k.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: k.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              KAvatar(
                initials: initialsOf(app.userName ?? ''),
                size: 64,
                photoUrl: pending ? app.pendingPhotoUrl : live,
                headers: pending ? app.authHeaders : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.photoSectionTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(icon, size: 16, color: color),
                        const SizedBox(width: 6),
                        Flexible(child: Text(status, style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w500))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (rejectNote != null && !pending) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: k.error.withValues(alpha: .08), borderRadius: BorderRadius.circular(10)),
              child: Text(rejectNote, style: TextStyle(fontSize: 13, height: 1.5, color: k.ink)),
            ),
          ],
          const SizedBox(height: 12),
          Text(t.photoGuidelines, style: TextStyle(fontSize: 13, height: 1.6, color: k.ink2)),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _uploading ? null : _pick,
            icon: _uploading
                ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(TablerIcons.camera, size: 18),
            label: Text(live != null || pending ? t.photoChange : t.photoUpload),
          ),
        ],
      ),
    );
  }
}
