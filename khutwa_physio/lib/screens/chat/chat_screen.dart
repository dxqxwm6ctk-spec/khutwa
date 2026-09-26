import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../models/chat_message.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// One-tap suggestions shown above the composer, per side of the chat.
const _patientReplies = <Bi>[
  Bi('تمام، بستناك', 'Great, see you then'),
  Bi('بتأخر ١٠ دقايق', 'I will be 10 min late'),
  Bi('المصعد معطّل', 'The lift is out'),
  Bi('عندي ألم اليوم', 'I am in pain today'),
];
const _therapistReplies = <Bi>[
  Bi('أنا في الطريق', 'I am on my way'),
  Bi('وصلت، أنا تحت البيت', 'I have arrived, I am downstairs'),
  Bi('بتأخر ١٠ دقايق', 'I will be 10 min late'),
  Bi('جهّز مساحة فارغة ومنشفة لو سمحت', 'Please have some floor space and a towel ready'),
];

/// Chat with the other party of a booking. Patients reach it with the
/// therapist selected ([AppState.selectedProviderId]); therapists call
/// [AppState.openChat] first. New messages arrive over the realtime socket;
/// while it is down the thread is re-fetched every 20 s instead.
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

  @override
  void initState() {
    super.initState();
    _app = pv.Provider.of<AppState>(context, listen: false);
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
    final body = text ?? controller.text;
    if (body.trim().isEmpty || partner == null) return;
    if (text == null) controller.clear();
    final sent = await _app.sendChatMessage(partner.id, body);
    // Give the typed text back so it isn't lost.
    if (!sent && text == null && controller.text.isEmpty) {
      controller.text = body;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final p = app.chatPartner;
    final quickReplies = app.isTherapist ? _therapistReplies : _patientReplies;

    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: _resolving
              ? const CircularProgressIndicator()
              : Text(lang == 'ar' ? 'تعذّر فتح المحادثة' : 'Could not open this chat',
                  style: const TextStyle(color: KColors.muted)),
        ),
      );
    }
    final online = app.chatPartnerOnline;
    final statusColor = online ? KColors.success : KColors.mutedFainter;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: KColors.tealTint,
              child: Text(p.initials.pick(lang), style: const TextStyle(color: KColors.teal, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name.pick(lang), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Row(
                  children: [
                    Container(width: 7, height: 7, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text(
                      online ? (lang == 'ar' ? 'متصل الآن' : 'Online') : (lang == 'ar' ? 'غير متصل' : 'Offline'),
                      style: TextStyle(fontSize: 11.5, color: statusColor),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: app.chatMessages.isEmpty
                ? Center(
                    child: app.chatLoading
                        ? const CircularProgressIndicator()
                        : Text(lang == 'ar' ? 'ابدأ المحادثة' : 'Say hello', style: const TextStyle(color: KColors.muted)),
                  )
                : ListView.builder(
              // Reversed so the newest message stays in view as more arrive.
              reverse: true,
              padding: const EdgeInsets.all(18),
              itemCount: app.chatMessages.length,
              itemBuilder: (context, i) {
                final m = app.chatMessages[app.chatMessages.length - 1 - i];
                return Align(
                  alignment: m.fromPatient ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    decoration: BoxDecoration(
                      color: m.fromPatient ? KColors.teal : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(m.fromPatient ? 20 : 6),
                        bottomRight: Radius.circular(m.fromPatient ? 6 : 20),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.text.pick(lang), style: TextStyle(fontSize: 14, height: 1.7, color: m.fromPatient ? Colors.white : KColors.ink)),
                        const SizedBox(height: 5),
                        Text(m.time.pick(lang), style: TextStyle(fontSize: 10.5, color: m.fromPatient ? Colors.white70 : KColors.mutedFainter)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: quickReplies.length,
                      separatorBuilder: (context, i) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final label = quickReplies[i].pick(lang);
                        return Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(99),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(99),
                            onTap: () => _send(label),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 13),
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), border: Border.all(color: KColors.cardBorder)),
                              alignment: Alignment.center,
                              child: Text(label, style: const TextStyle(fontSize: 13, color: KColors.bodyText)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          decoration: InputDecoration(hintText: t.typeMessage),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Material(
                        color: KColors.teal,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _send(),
                          child: const SizedBox(width: 50, height: 50, child: Icon(Icons.send_rounded, color: Colors.white, size: 19)),
                        ),
                      ),
                    ],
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

