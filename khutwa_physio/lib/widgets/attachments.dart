import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;
import 'package:url_launcher/url_launcher.dart';

import '../models/visit.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';

/// Opens an attachment: images in an in-app viewer, PDFs in the device's
/// viewer/browser, both through a short-lived signed link.
Future<void> openAttachment(BuildContext context, String appointmentId, VisitFile f) async {
  final app = pv.Provider.of<AppState>(context, listen: false);
  final url = f.url.isNotEmpty ? f.url : await app.attachmentLink(appointmentId, f.id);
  if (url == null || !context.mounted) return;
  if (!f.isImage) {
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
            title: Text(app.isArabic ? f.titleAr : f.titleEn, style: const TextStyle(fontWeight: FontWeight.w600)),
            trailing: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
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

/// Lets the patient pick a photo or PDF (≤ 5 MB) and attach it to a booking.
Future<void> pickAndUploadAttachment(BuildContext context, String appointmentId) async {
  final app = pv.Provider.of<AppState>(context, listen: false);
  final ar = app.isArabic;
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'heic', 'pdf'],
  );
  if (file == null) return;
  final size = await file.length() ?? 0;
  if (size > 5 * 1024 * 1024) {
    app.showToast(ar ? 'الحد الأقصى 5 ميجابايت للملف' : 'Files must be 5 MB or smaller');
    return;
  }
  final bytes = await file.readAsBytes();
  if (await app.uploadAttachment(appointmentId, bytes: bytes, name: file.name)) {
    app.showToast(ar ? 'تم إرفاق الملف' : 'File attached');
  }
}

/// A list of a booking's attachments; tapping opens one. With [canUpload]
/// (the patient), shows an add button and lets them remove their own files.
class AttachmentList extends StatelessWidget {
  const AttachmentList({super.key, required this.appointmentId, required this.files, this.canUpload = false});

  final String appointmentId;
  final List<VisitFile> files;
  final bool canUpload;

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context);
    final ar = app.isArabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (files.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              canUpload
                  ? (ar ? 'أرفق صور أشعة أو تقارير ليطّلع عليها الأخصائي قبل الزيارة' : 'Attach X-rays or reports for the therapist to review before the visit')
                  : (ar ? 'لا توجد مرفقات' : 'No attachments'),
              style: const TextStyle(fontSize: 12.5, color: KColors.mutedFaint),
            ),
          ),
        for (final f in files)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => openAttachment(context, appointmentId, f),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: KColors.cardBorder)),
                  child: Row(
                    children: [
                      Icon(f.isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined, color: f.isImage ? KColors.orange : KColors.teal),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ar ? f.titleAr : f.titleEn, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                            if ((ar ? f.metaAr : f.metaEn).isNotEmpty)
                              Text(ar ? f.metaAr : f.metaEn, style: const TextStyle(fontSize: 11.5, color: KColors.mutedFaint)),
                          ],
                        ),
                      ),
                      if (canUpload && f.uploadedById == app.userId)
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, size: 20, color: KColors.mutedFaint),
                          onPressed: () => app.deleteAttachment(appointmentId, f.id),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (canUpload)
          OutlinedButton.icon(
            onPressed: () => pickAndUploadAttachment(context, appointmentId),
            icon: const Icon(Icons.attach_file_rounded, size: 18),
            label: Text(ar ? 'إرفاق صورة أو تقرير' : 'Attach a photo or report'),
          ),
      ],
    );
  }
}
