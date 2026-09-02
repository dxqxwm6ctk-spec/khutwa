import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  bool typing = false;
  Timer? _typingTimer;

  @override
  void dispose() {
    controller.dispose();
    _typingTimer?.cancel();
    super.dispose();
  }

  void _send([String? text]) {
    final app = pv.Provider.of<AppState>(context, listen: false);
    final body = text ?? controller.text;
    if (body.trim().isEmpty) return;
    app.sendChatMessage(body);
    controller.clear();
    setState(() => typing = true);
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() => typing = false);
      app.receiveAutoReply();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final p = MockData.providerById(app.selectedProviderId);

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
                    Container(width: 7, height: 7, decoration: const BoxDecoration(color: KColors.success, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text(lang == 'ar' ? 'متصل الآن' : 'Online', style: const TextStyle(fontSize: 11.5, color: KColors.success)),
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
            child: ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: app.chatMessages.length + (typing ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == app.chatMessages.length) {
                  return const Align(alignment: Alignment.centerLeft, child: _TypingBubble());
                }
                final m = app.chatMessages[i];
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
                      itemCount: MockData.quickReplies.length,
                      separatorBuilder: (context, i) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final label = MockData.quickReplies[i].pick(lang);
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

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Dot(),
          SizedBox(width: 5),
          _Dot(),
          SizedBox(width: 5),
          _Dot(),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(width: 7, height: 7, decoration: const BoxDecoration(color: KColors.teal, shape: BoxShape.circle));
  }
}
