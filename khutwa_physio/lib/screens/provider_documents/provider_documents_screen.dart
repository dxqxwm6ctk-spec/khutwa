import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/therapist_document.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/attachments.dart';
import '../../widgets/k_ui.dart';

/// Licence and documents (from Me → Licence): the four papers an admin
/// checks before approving the account, plus any others. Each is a photo or
/// PDF up to 5 MB; tapping an uploaded one opens it.
class ProviderDocumentsScreen extends StatefulWidget {
  const ProviderDocumentsScreen({super.key});

  @override
  State<ProviderDocumentsScreen> createState() => _ProviderDocumentsScreenState();
}

class _ProviderDocumentsScreenState extends State<ProviderDocumentsScreen> {
  /// The kind being uploaded right now (shows a spinner on that row).
  String? _uploading;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => pv.Provider.of<AppState>(context, listen: false).loadMyDocuments());
  }

  Future<void> _upload(String kind) async {
    final app = pv.Provider.of<AppState>(context, listen: false);
    final t = AppLocalizations.of(context)!;
    final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'heic', 'pdf']);
    if (file == null) return;
    if ((await file.length() ?? 0) > 5 * 1024 * 1024) {
      setState(() => _error = t.fileTooBig);
      return;
    }
    setState(() {
      _uploading = kind;
      _error = null;
    });
    await app.uploadMyDocument(kind, bytes: await file.readAsBytes(), name: file.name);
    if (mounted) setState(() => _uploading = null);
  }

  Future<void> _remove(TherapistDocument d) async {
    final app = pv.Provider.of<AppState>(context, listen: false);
    final t = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(t.docRemoveConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.cancel)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(t.delete)),
        ],
      ),
    );
    if (ok == true) await app.deleteMyDocument(d.id);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final docs = app.myDocuments;
    final labels = {
      'LICENSE': t.docLicense,
      'CERTIFICATE': t.docCertificate,
      'STUDENT_ID': app.isArabic ? 'إثبات التسجيل الجامعي' : 'University enrolment letter',
      'ID': t.docId,
      'DEGREE': t.docDegree,
      'CLEARANCE': t.docClearance,
    };
    // Which papers depend on the category (dry cupping has no licence); the
    // backend says which, with the physiotherapy set as the fallback.
    final kinds = (app.application?['requiredDocuments'] as List?)?.cast<String>() ?? const ['LICENSE', 'ID', 'DEGREE', 'CLEARANCE'];
    final required = <(String, String)>[for (final kind in kinds) (kind, labels[kind] ?? kind)];
    final others = docs.where((d) => d.kind == 'OTHER').toList();

    return Scaffold(
      appBar: KTopBar(title: t.documentsTitle, onBack: () => context.canPop() ? context.pop() : context.go(app.therapistApproved ? '/provider/me' : '/provider/apply')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 32),
        children: [
          Text(t.documentsIntro, style: TextStyle(fontSize: 14, color: k.ink2, height: 1.6)),
          const SizedBox(height: 16),
          if (docs.isEmpty && app.myDocumentsLoading)
            const KSkeleton(height: 260)
          else ...[
            _Group(
              children: [
                for (final (kind, label) in required)
                  _DocRow(
                    label: label,
                    doc: docs.where((d) => d.kind == kind).lastOrNull,
                    uploading: _uploading == kind,
                    onUpload: () => _upload(kind),
                    onRemove: _remove,
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(t.docOther, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
            const SizedBox(height: 8),
            if (others.isNotEmpty)
              _Group(
                children: [
                  for (final d in others) _DocRow(label: d.name, doc: d, uploading: false, onUpload: () {}, onRemove: _remove, showName: false),
                ],
              ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _uploading == null ? () => _upload('OTHER') : null,
                icon: _uploading == 'OTHER'
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(TablerIcons.plus, size: 20),
                label: Text(t.docAddOther),
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(TablerIcons.alert_circle, size: 16, color: k.error),
                const SizedBox(width: 6),
                Expanded(child: Text(_error!, style: TextStyle(fontSize: 14, color: k.error))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.lg), border: Border.all(color: k.line)),
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(color: k.line, height: 1),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// One document slot: its name and file (or "not uploaded yet"), with an
/// upload button, or — once uploaded — open on tap and a remove button.
class _DocRow extends StatelessWidget {
  const _DocRow({
    required this.label,
    required this.doc,
    required this.uploading,
    required this.onUpload,
    required this.onRemove,
    this.showName = true,
  });

  final String label;
  final TherapistDocument? doc;
  final bool uploading;
  final VoidCallback onUpload;
  final void Function(TherapistDocument) onRemove;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final d = doc;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final app = pv.Provider.of<AppState>(context, listen: false);
    return InkWell(
      onTap: d == null ? null : () => openFileLink(context, title: label, isImage: d.isImage, link: () => app.myDocumentLink(d.id)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: d == null ? k.surfaceSunken : k.accentSoft, borderRadius: BorderRadius.circular(KRadius.md)),
              child: Icon(
                d == null ? TablerIcons.file_upload : (d.isImage ? TablerIcons.photo : TablerIcons.file_type_pdf),
                size: 20,
                color: d == null ? k.ink2 : k.accentStrong,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: k.ink), overflow: TextOverflow.ellipsis),
                  Text(
                    d == null ? t.docNotUploaded : (showName ? '\u2068${d.name}\u2069 · ${_size(d.sizeBytes, ar)}' : _size(d.sizeBytes, ar)),
                    style: TextStyle(fontSize: 13, color: d == null ? k.ink3 : k.ink2),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (uploading)
              const Padding(padding: EdgeInsets.all(12), child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)))
            else if (d == null)
              OutlinedButton(onPressed: onUpload, child: Text(t.docUpload))
            else
              IconButton(
                tooltip: t.delete,
                onPressed: () => onRemove(d),
                icon: Icon(TablerIcons.trash, size: 20, color: k.ink3),
              ),
          ],
        ),
      ),
    );
  }
}

String _size(int bytes, bool ar) {
  if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} ${ar ? 'ميغابايت' : 'MB'}';
  return '${(bytes / 1024).ceil()} ${ar ? 'كيلوبايت' : 'KB'}';
}
