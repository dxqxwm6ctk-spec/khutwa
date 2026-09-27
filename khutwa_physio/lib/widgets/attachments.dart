import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart' as pv;
import 'package:url_launcher/url_launcher.dart';

import '../models/visit.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';

/// Opens an attachment: images in an in-app viewer, PDFs in the device's
/// viewer/browser, both through a short-lived signed link.
Future<void> openAttachment(BuildContext context, String appointmentId, VisitFile f) {
  final app = pv.Provider.of<AppState>(context, listen: false);
  return openFileLink(
    context,
    title: app.isArabic ? f.titleAr : f.titleEn,
    isImage: f.isImage,
    link: () async => f.url.isNotEmpty ? f.url : await app.attachmentLink(appointmentId, f.id),
  );
}

/// Shows an image in an in-app viewer, or hands a PDF to the device, once
/// [link] has produced a signed URL.
Future<void> openFileLink(BuildContext context, {required String title, required bool isImage, required Future<String?> Function() link}) async {
  final app = pv.Provider.of<AppState>(context, listen: false);
  final url = await link();
  if (url == null || !context.mounted) return;
  if (!isImage) {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: IconButton(icon: const Icon(TablerIcons.x), onPressed: () => Navigator.of(ctx).pop()),
          ),
          Flexible(
            child: InteractiveViewer(
              child: Image.network(
                url,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : const Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()),
                errorBuilder: (_, _, _) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(app.isArabic ? 'تعذّر عرض الصورة' : "Couldn't show this image"),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Lets the user pick a photo or PDF and attach it to a booking. Returns
/// an error message for the caller to show inline (the file is over 5 MB),
/// or null.
Future<String?> pickAndUploadAttachment(BuildContext context, String appointmentId) async {
  final app = pv.Provider.of<AppState>(context, listen: false);
  final ar = app.isArabic;
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'heic', 'pdf'],
  );
  if (file == null) return null;
  final size = await file.length() ?? 0;
  if (size > 5 * 1024 * 1024) return ar ? 'الملف أكبر من 5 ميغابايت' : 'The file is larger than 5 MB';
  final bytes = await file.readAsBytes();
  if (await app.uploadAttachment(appointmentId, bytes: bytes, name: file.name)) {
    app.showToast(ar ? 'تم إرفاق الملف' : 'File attached');
  }
  return null;
}

/// A booking's attachments as file chips; tapping one opens it. With
/// [canUpload] there is a paperclip button to add a photo or PDF, and the
/// user's own files can be removed.
class AttachmentList extends StatefulWidget {
  const AttachmentList({super.key, required this.appointmentId, required this.files, this.canUpload = false});

  final String appointmentId;
  final List<VisitFile> files;
  final bool canUpload;

  @override
  State<AttachmentList> createState() => _AttachmentListState();
}

class _AttachmentListState extends State<AttachmentList> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = app.isArabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final f in widget.files)
              Material(
                color: k.surfaceSunken,
                borderRadius: BorderRadius.circular(KRadius.sm),
                child: InkWell(
                  borderRadius: BorderRadius.circular(KRadius.sm),
                  onTap: () => openAttachment(context, widget.appointmentId, f),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 36),
                    padding: const EdgeInsetsDirectional.only(start: 10, end: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(f.isImage ? TablerIcons.photo : TablerIcons.file_type_pdf, size: 18, color: k.ink2),
                        const SizedBox(width: 6),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Text(
                            ar ? f.titleAr : f.titleEn,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: k.ink),
                          ),
                        ),
                        if (widget.canUpload && f.uploadedById == app.userId)
                          IconButton(
                            tooltip: ar ? 'حذف' : 'Remove',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(TablerIcons.x, size: 16, color: k.ink3),
                            onPressed: () => app.deleteAttachment(widget.appointmentId, f.id),
                          )
                        else
                          const SizedBox(width: 6),
                      ],
                    ),
                  ),
                ),
              ),
            if (widget.canUpload)
              Tooltip(
                message: ar ? 'إرفاق صورة أو تقرير' : 'Attach a photo or report',
                child: InkWell(
                  borderRadius: BorderRadius.circular(KRadius.md),
                  onTap: () async {
                    final error = await pickAndUploadAttachment(context, widget.appointmentId);
                    if (mounted) setState(() => _error = error);
                  },
                  child: CustomPaint(
                    painter: _DashedBorder(color: k.lineStrong),
                    child: SizedBox.square(dimension: 40, child: Icon(TablerIcons.paperclip, size: 20, color: k.ink2)),
                  ),
                ),
              ),
          ],
        ),
        if (widget.files.isEmpty && !widget.canUpload)
          Text(ar ? 'لا توجد مرفقات' : 'No attachments', style: TextStyle(fontSize: 14, color: k.ink3)),
        if (widget.canUpload && widget.files.isEmpty) ...[
          const SizedBox(height: 6),
          Text(
            ar ? 'صور أو ملفات PDF، حتى 5 ميغابايت.' : 'Images or PDF, up to 5 MB.',
            style: TextStyle(fontSize: 13, color: k.ink3),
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
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(KRadius.md)));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
