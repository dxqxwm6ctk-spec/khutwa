import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/support_thread.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// A user may send up to this many messages before an admin accepts the
/// conversation — mirrors PENDING_MESSAGE_LIMIT in support.service.ts.
const _pendingMessageLimit = 3;

/// 14 Support chat: a single conversation between the current user and the
/// admin team (not a specific admin). New threads start PENDING and can take
/// up to 3 messages before an admin accepts; from there it's a normal
/// back-and-forth until an admin closes it.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final controller = TextEditingController();
  late final AppState _app;
  Timer? _poll;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _app = pv.Provider.of<AppState>(context, listen: false);
    controller.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _app.loadSupportThread());
    _poll = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!_app.realtime.connected) _app.loadSupportThread(quiet: true);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = controller.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    final ok = await _app.sendSupportMessage(body);
    if (ok) controller.clear();
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _startNew() async {
    setState(() => _sending = true);
    await _app.startSupportThread();
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final thread = app.supportThread;

    return Scaffold(
      appBar: KTopBar(title: t.supportChatTitle, onBack: () => context.pop()),
      body: app.supportLoading && thread == null
          ? const _BubblesSkeleton()
          : thread == null
              ? _StartView(busy: _sending, onStart: _startNew)
              : Column(
                  children: [
                    if (thread.status == SupportThreadStatus.pending) _Banner(text: t.supportPendingBanner, tone: k.warningSoft, fg: k.warningInk),
                    if (thread.status == SupportThreadStatus.closed) _Banner(text: t.supportClosedBanner, tone: k.surfaceSunken, fg: k.ink2),
                    Expanded(
                      child: thread.messages.isEmpty
                          ? SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 80),
                                child: KEmptyState(icon: TablerIcons.headset, title: t.supportEmptyTitle, body: t.supportEmptyBody),
                              ),
                            )
                          : ListView(
                              reverse: true,
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                              children: [for (final m in thread.messages.reversed) _Bubble(message: m)],
                            ),
                    ),
                    _Composer(
                      thread: thread,
                      controller: controller,
                      sending: _sending,
                      onSend: _send,
                      onStartNew: _startNew,
                    ),
                  ],
                ),
    );
  }
}

class _StartView extends StatelessWidget {
  const _StartView({required this.busy, required this.onStart});

  final bool busy;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(KSpace.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KEmptyState(
              icon: TablerIcons.headset,
              title: t.supportEmptyTitle,
              body: t.supportEmptyBody,
              actionLabel: t.supportStartNew,
              onAction: busy ? null : onStart,
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.tone, required this.fg});

  final String text;
  final Color tone;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: tone,
      padding: const EdgeInsets.symmetric(horizontal: KSpace.screen, vertical: 10),
      child: Text(text, style: TextStyle(fontSize: 13, color: fg, height: 1.4)),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.thread,
    required this.controller,
    required this.sending,
    required this.onSend,
    required this.onStartNew,
  });

  final SupportThread thread;
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;
  final VoidCallback onStartNew;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';

    if (thread.status == SupportThreadStatus.closed) {
      return Container(
        decoration: BoxDecoration(color: k.surface, border: Border(top: BorderSide(color: k.line))),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 8),
          child: FilledButton(onPressed: sending ? null : onStartNew, child: Text(t.supportStartNew)),
        ),
      );
    }

    final sentByUser = thread.messages.where((m) => !m.fromAdmin).length;
    final atLimit = thread.status == SupportThreadStatus.pending && sentByUser >= _pendingMessageLimit;
    final canType = controller.text.trim().isNotEmpty && !atLimit;

    return Container(
      decoration: BoxDecoration(color: k.surface, border: Border(top: BorderSide(color: k.line))),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (atLimit)
              Padding(
                padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 0),
                child: Text(t.supportLimitReached, style: TextStyle(fontSize: 13, color: k.ink3)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      enabled: !atLimit,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSend(),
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
                      color: canType ? k.accent : k.surfaceSunken,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: canType ? onSend : null,
                        child: SizedBox.square(
                          dimension: 48,
                          child: Transform.flip(
                            flipX: ar,
                            child: Icon(TablerIcons.send, size: 22, color: canType ? k.onAccent : k.ink3),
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
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final mine = !message.fromAdmin;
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
              child: Text(message.text, style: TextStyle(fontSize: 16, height: 1.55, color: fg)),
            ),
          ),
          const SizedBox(height: 4),
          Text(message.time, style: TextStyle(fontSize: 12, color: k.ink3)),
        ],
      ),
    );
  }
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
