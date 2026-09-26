import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import '../state/app_state.dart';

/// Bottom sheet for saving a new address; the saved address becomes the
/// booking's selected one. Addresses are typed, not geocoded.
Future<void> showAddAddressSheet(BuildContext context) async {
  final app = pv.Provider.of<AppState>(context, listen: false);
  final ar = app.isArabic;
  final title = TextEditingController();
  final detail = TextEditingController();
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ar ? 'عنوان جديد' : 'New address', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          TextField(controller: title, decoration: InputDecoration(hintText: ar ? 'الاسم (مثلاً: البيت)' : 'Label (e.g. Home)')),
          const SizedBox(height: 10),
          TextField(
            controller: detail,
            maxLines: 2,
            decoration: InputDecoration(hintText: ar ? 'المنطقة، الشارع، العمارة، الطابق' : 'Area, street, building, floor'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              if (title.text.trim().isEmpty || detail.text.trim().isEmpty) return;
              final ok = await app.addAddress(title: title.text, detail: detail.text);
              if (ctx.mounted) Navigator.of(ctx).pop(ok);
            },
            child: Text(ar ? 'حفظ العنوان' : 'Save address'),
          ),
        ],
      ),
    ),
  );
  title.dispose();
  detail.dispose();
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ar ? 'تم حفظ العنوان' : 'Address saved')));
  }
}
