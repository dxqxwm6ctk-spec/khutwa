import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../models/chat_message.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/attachments.dart';
import '../../widgets/k_ui.dart';

/// One-tap suggestions shown above the composer, per side of the chat.
const _patientReplies = <Bi>[
  Bi('تمام، أراك قريباً', 'Great, see you soon'),
  Bi('سأتأخر 10 دقائق', "I'll be 10 minutes late"),
  Bi('المصعد معطّل', 'The lift is out of order'),
];
const _therapistReplies = <Bi>[
  Bi('أنا في الطريق', "I'm on my way"),
  Bi('وصلت، أنا تحت البناية', "I'm here, downstairs"),
  Bi('جهّزوا مساحة على الأرض ومنشفة', 'Please have some floor space and a towel ready'),
];

/// 13 Chat with the other party of a booking. Patients reach it with the
/// therapist selected ([AppState.selectedProviderId]); therapists call
/// [AppState.openChat] first. New messages arrive over the realtime socket;
/// while it is down the thread is re-fetched every 20 s instead. A message
/// that fails to send stays in the thread with a retry link.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  late final AppState _app;
  Timer? _poll;
  bool _resolving = true;

  /// Messages that didn't reach the server, shown after the thread.
  final List<String> _failed = [];
  bool _sendingFile = false;

  @override
  void initState() {
    super.initState();
    _app = pv.Provider.of<AppState>(context, listen: false);
    controller.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final app = _app;
    if (app.isPatient && app.selectedProviderId.isNotEmpty) {
      if (app.selectedProviderDetail?.id != app.selectedProviderId) {
        await app.loadSelectedProvider();
      }
      final p = app.selectedProviderDetail;
      if (p != null && p.id == app.selectedProviderId) {
        app.openChat(ChatPartner(id: p.id, name: p.name, initials: p.initials));
      }
    }
    if (!mounted) return;
    setState(() => _resolving = false);
    final partner = app.chatPartner;
    if (partner == null) return;
    app.loadChatThread(partner.id);
    app.loadChatPresence(partner.id);
    _poll = Timer.periodic(const Duration(seconds: 20), (_) {
      app.loadChatPresence(partner.id);
      if (!app.realtime.connected) app.loadChatThread(partner.id, quiet: true);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _app.closeChat();
    controller.dispose();
    super.dispose();
  }

  Future<void> _send([String? text]) async {
    final partner = _app.chatPartner;
    final body = (text ?? controller.text).trim();
    if (body.isEmpty || partner == null) return;
    if (text == null) controller.clear();
    final sent = await _app.sendChatMessage(partner.id, body);
    if (!sent && mounted) setState(() => _failed.add(body));
  }

  /// Picks a photo or PDF (up to 5 MB) and sends it.
  Future<void> _attach() async {
    final partner = _app.chatPartner;
    if (partner == null || _sendingFile) return;
    final t = AppLocalizations.of(context)!;
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'heic', 'pdf'],
    );
    if (file == null) return;
    if ((await file.length() ?? 0) > 5 * 1024 * 1024) {
      _app.showToast(t.fileTooBig);
      return;
    }
    setState(() => _sendingFile = true);
    await _app.sendChatFile(partner.id, bytes: await file.readAsBytes(), name: file.name);
    if (mounted) setState(() => _sendingFile = false);
  }

  Future<void> _retry(int i) async {
    final body = _failed[i];
    setState(() => _failed.removeAt(i));
    await _send(body);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;
    final p = app.chatPartner;
    final quickReplies = app.isTherapist ? _therapistReplies : _patientReplies;

    if (p == null) {
      return Scaffold(
        appBar: KTopBar(onBack: () => context.pop()),
        body: _resolving
            ? const _BubblesSkeleton()
            : Center(child: Text(t.chatOpenError, style: TextStyle(color: k.ink2))),
      );
    }

    // The booking this chat belongs to, when it's one of the patient's.
    final booking = app.upcomingBookings.where((b) => b.providerId == p.id).firstOrNull;
    final online = app.chatPartnerOnline;
    final name = p.name.pick(lang);
    final messages = app.chatMessages;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          decoration: BoxDecoration(color: k.surface, border: Border(bottom: BorderSide(color: k.line))),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  KBackButton(onPressed: () => context.pop()),
                  const SizedBox(width: 4),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      KAvatar(initials: p.initials.pick(lang), size: 40, mine: true),
                      PositionedDirectional(
                        bottom: -1,
                        start: -1,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: online ? k.accent : k.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: online ? k.surface : k.ink3, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink), overflow: TextOverflow.ellipsis),
                        Text(online ? t.onlineNow : t.offline, style: TextStyle(fontSize: 13, color: online ? k.accent : k.ink2)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty && _failed.isEmpty
                ? (app.chatLoading
                    ? const _BubblesSkeleton()
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 80),
                          child: KEmptyState(icon: TablerIcons.message_circle, title: t.sayHello, body: t.chatEmptyBody(firstNameOf(name))),
                        ),
                      ))
                : ListView(
                    // Reversed so the newest message stays in view as more arrive.
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    children: [
                      for (var i = _failed.length - 1; i >= 0; i--)
                        _FailedBubble(text: _failed[i], onRetry: () => _retry(i)),
                      for (final m in messages.reversed) _Bubble(message: m, lang: lang),
                      if (booking != null && booking.scheduledAt != null)
                        Center(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: k.surfaceSunken, borderRadius: BorderRadius.circular(KRadius.pill)),
                            child: Text(
                              t.bookingContext(bookingRef(booking.id), relativeDay(booking.scheduledAt!, ar)),
                              style: TextStyle(fontSize: 13, color: k.ink2),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          Container(
            decoration: BoxDecoration(color: k.surface, border: Border(top: BorderSide(color: k.line))),
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 52,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      itemCount: quickReplies.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final label = quickReplies[i].pick(lang);
                        return Material(
                          color: k.surface,
                          shape: StadiumBorder(side: BorderSide(color: k.lineStrong)),
                          child: InkWell(
                            customBorder: const StadiumBorder(),
                            onTap: () => _send(label),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Center(child: Text(label, style: TextStyle(fontSize: 14, color: k.ink))),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: t.attachFile,
                          onPressed: _sendingFile ? null : _attach,
                          icon: _sendingFile
                              ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: k.ink2))
                              : Icon(TablerIcons.paperclip, size: 22, color: k.ink2),
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: TextField(
                            controller: controller,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            style: TextStyle(fontSize: 16, color: k.ink),
                            decoration: InputDecoration(
                              hintText: t.typeMessage,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: k.lineStrong)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: k.lineStrong)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: k.accent, width: 1.5)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Tooltip(
                          message: t.send,
                          child: Material(
                            color: controller.text.trim().isEmpty ? k.surfaceSunken : k.accent,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: controller.text.trim().isEmpty ? null : () => _send(),
                              child: SizedBox.square(
                                dimension: 48,
                                // The send arrow points the way text flows.
                                child: Transform.flip(
                                  flipX: ar,
                                  child: Icon(
                                    TablerIcons.send,
                                    size: 22,
                                    color: controller.text.trim().isEmpty ? k.ink3 : k.onAccent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mine: `accent` fill at the end side, tail corner at bottom-end. Theirs:
/// `surface` with a `line` border at the start side, tail at bottom-start.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.lang});

  final ChatMessage message;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final mine = message.fromPatient;
    final text = message.text.pick(lang);
    final file = message.file;
    final fg = mine ? k.onAccent : k.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: mine ? k.accent : k.surface,
                border: mine ? null : Border.all(color: k.line),
                borderRadius: BorderRadiusDirectional.only(
                  topStart: const Radius.circular(14),
                  topEnd: const Radius.circular(14),
                  bottomStart: Radius.circular(mine ? 14 : 4),
                  bottomEnd: Radius.circular(mine ? 4 : 14),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (file != null)
                    InkWell(
                      borderRadius: BorderRadius.circular(KRadius.sm),
                      onTap: () => openFileLink(
                        context,
                        title: file.name,
                        isImage: file.isImage,
                        link: () => pv.Provider.of<AppState>(context, listen: false).chatAttachmentLink(file.id),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(file.isImage ? TablerIcons.photo : TablerIcons.file_type_pdf, size: 22, color: fg),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(file.name, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: fg)),
                                  Text(_size(file.sizeBytes, lang == 'ar'), style: TextStyle(fontSize: 12, color: fg.withValues(alpha: .8))),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (file != null && text.isNotEmpty) const SizedBox(height: 6),
                  if (text.isNotEmpty) Text(text, style: TextStyle(fontSize: 16, height: 1.55, color: fg)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            mine ? '${message.time.pick(lang)} · ${message.readAt != null ? t.messageRead : t.messageSent}' : message.time.pick(lang),
            style: TextStyle(fontSize: 12, color: mine && message.readAt != null ? k.accentStrong : k.ink3),
          ),
        ],
      ),
    );
  }
}

/// `1.2 ميغابايت` / `340 KB`.
String _size(int bytes, bool ar) {
  if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} ${ar ? 'ميغابايت' : 'MB'}';
  return '${(bytes / 1024).ceil()} ${ar ? 'كيلوبايت' : 'KB'}';
}

class _FailedBubble extends StatelessWidget {
  const _FailedBubble({required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
            child: CustomPaint(
              painter: _DashedRRect(color: k.errorLine),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Text(text, style: TextStyle(fontSize: 16, height: 1.55, color: k.ink2)),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(TablerIcons.alert_circle, size: 14, color: k.error),
              const SizedBox(width: 4),
              Text('${t.notSent} · ', style: TextStyle(fontSize: 13, color: k.error)),
              GestureDetector(
                onTap: onRetry,
                child: Text(
                  t.retry,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: k.error, decoration: TextDecoration.underline, decorationColor: k.error),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashedRRect extends CustomPainter {
  _DashedRRect({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRect old) => old.color != color;
}

class _BubblesSkeleton extends StatelessWidget {
  const _BubblesSkeleton();

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    Widget bubble(double w, bool mine) => Align(
          alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
          child: Container(
            width: w,
            height: 44,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: mine ? k.accentSoft : k.surfaceSunken, borderRadius: BorderRadius.circular(14)),
          ),
        );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [bubble(220, false), bubble(170, true), bubble(240, false)],
    );
  }
}
