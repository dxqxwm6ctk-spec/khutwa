import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../core/links.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/therapist_photo_card.dart';
import '../../widgets/phone_verify_sheet.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// Where a signed-up therapist waits until an admin approves them. While the
/// application is a draft (or sent back for documents) it lists the steps
/// left; once sent it shows the review status. A decision arrives live
/// (`verification:update`), and on approval the router moves them into the
/// app.
class ProviderApplyScreen extends StatefulWidget {
  const ProviderApplyScreen({super.key});

  @override
  State<ProviderApplyScreen> createState() => _ProviderApplyScreenState();
}

class _ProviderApplyScreenState extends State<ProviderApplyScreen> with WidgetsBindingObserver {
  bool _submitting = false;

  AppState get _app => pv.Provider.of<AppState>(context, listen: false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _app.loadApplication();
      _app.loadConfig();
      _app.loadMyDocuments();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Coming back to the app may mean a decision was made meanwhile.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _app.loadApplication();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.applySubmitConfirmTitle),
        content: Text(t.applySubmitConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.cancel)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(t.applySend)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (!await ensurePhoneVerified(context, PhoneVerifyReason.application) || !mounted) return;
    setState(() => _submitting = true);
    final sent = await _app.submitApplication();
    if (!mounted) return;
    setState(() => _submitting = false);
    if (sent) showKToast(context, t.applySent);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final a = app.application;
    final stage = a?['stage'] as String? ?? app.therapistStage ?? 'NEW';
    final editable = a?['editable'] as bool? ?? false;

    Widget body;
    if (a == null) {
      body = app.applicationLoading
          ? ListView(padding: const EdgeInsets.all(KSpace.screen), children: const [KSkeleton(height: 120), SizedBox(height: 16), KSkeleton(height: 220)])
          : ListView(padding: const EdgeInsets.all(KSpace.screen), children: [KErrorBlock(title: t.loadErrorTitle, body: t.loadErrorBody, onRetry: app.loadApplication)]);
    } else if (stage == 'REJECTED') {
      body = _Rejected(note: a['reviewNote'] as String?);
    } else if (editable) {
      body = _Steps(application: a, submitting: _submitting, onSubmit: _submit);
    } else {
      body = _UnderReview(application: a);
    }

    return Scaffold(
      appBar: KTopBar(
        title: t.applyTitle,
        actions: [
          KIconButton(
            icon: TablerIcons.bell,
            tooltip: t.notificationsTitle,
            onPressed: () => context.push('/provider/notifications'),
          ),
          PopupMenuButton<String>(
            icon: Icon(TablerIcons.dots_vertical, color: k.ink),
            onSelected: (v) {
              if (v == 'support') openWhatsapp(app.supportWhatsapp);
              if (v == 'logout') app.logout();
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'support', child: Text(t.applyContactSupport)),
              PopupMenuItem(value: 'logout', child: Text(t.logout)),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(onRefresh: app.loadApplication, child: body),
    );
  }
}

/// Draft or "needs changes": the three steps, with the reviewer's note on top
/// when the application was sent back.
class _Steps extends StatelessWidget {
  const _Steps({required this.application, required this.submitting, required this.onSubmit});

  final Map<String, dynamic> application;
  final bool submitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final sentBack = application['stage'] == 'DOCS_MISSING';
    final profileDone = application['profileComplete'] == true;
    final missing = (application['missingDocuments'] as List? ?? const []).length;
    final docsDone = missing == 0;
    final ready = profileDone && docsDone;

    return Column(
      children: [
        Expanded(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
            children: [
              Text(sentBack ? t.applyDocsHeading : t.applyDraftHeading, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(sentBack ? t.applyDocsBody : t.applyDraftBody, style: TextStyle(fontSize: 15, height: 1.6, color: k.ink2)),
              if (sentBack && (application['reviewNote'] as String?)?.isNotEmpty == true) ...[
                const SizedBox(height: 16),
                _NoteCard(note: application['reviewNote'] as String, tone: _Tone.warning),
              ],
              const SizedBox(height: 20),
              _StepTile(
                index: 1,
                title: t.applyStepDetails,
                subtitle: profileDone ? t.applyStepDetailsDone : t.applyStepDetailsTodo,
                done: profileDone,
                onTap: () => context.push('/provider/apply/details'),
              ),
              const SizedBox(height: 10),
              _StepTile(
                index: 2,
                title: t.applyStepDocs,
                subtitle: docsDone ? t.applyStepDocsDone : t.applyStepDocsTodo(4 - missing),
                done: docsDone,
                onTap: () => context.push('/provider/documents'),
              ),
              const SizedBox(height: 10),
              _StepTile(
                index: 3,
                title: t.applyStepSubmit,
                subtitle: ready ? t.applySubmitConfirmBody : t.applyStepSubmitTodo,
                done: false,
                enabled: ready,
              ),
              const SizedBox(height: 20),
              const TherapistPhotoCard(),
            ],
          ),
        ),
        KStickyBar(
          action: KPrimaryButton(
            label: sentBack ? t.applyResubmit : t.applySubmit,
            icon: TablerIcons.send,
            loading: submitting,
            onPressed: ready ? onSubmit : null,
          ),
        ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.index, required this.title, required this.subtitle, required this.done, this.onTap, this.enabled = true});

  final int index;
  final String title;
  final String subtitle;
  final bool done;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Opacity(
      opacity: enabled ? 1 : .55,
      child: KCard(
        onTap: enabled ? onTap : null,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: done ? k.accent : k.surfaceSunken),
              child: done
                  ? Icon(TablerIcons.check, size: 20, color: k.onAccent)
                  : Text('$index', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.ink2)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 13, height: 1.5, color: done ? k.accentStrong : k.ink2)),
                ],
              ),
            ),
            if (onTap != null && enabled) Icon(kForwardIcon(context), size: 20, color: k.ink3),
          ],
        ),
      ),
    );
  }
}

/// Sent and waiting: what happens next, and when it was sent.
class _UnderReview extends StatelessWidget {
  const _UnderReview({required this.application});

  final Map<String, dynamic> application;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final sentAt = DateTime.tryParse(application['submittedAt'] as String? ?? '')?.toLocal();
    final steps = [t.applyTimelineSent, t.applyTimelineReview, t.applyTimelineCall, t.applyTimelineLive];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(KSpace.screen, 16, KSpace.screen, 32),
      children: [
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(shape: BoxShape.circle, color: k.infoSoft),
            child: Icon(TablerIcons.hourglass_high, size: 34, color: k.info),
          ),
        ),
        const SizedBox(height: 16),
        Text(t.applyReviewHeading, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
        if (sentAt != null) ...[
          const SizedBox(height: 4),
          Text(t.applySubmittedOn(dayMonth(sentAt, ar)), textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: k.ink3)),
        ],
        const SizedBox(height: 12),
        Text(t.applyReviewBody, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.6, color: k.ink2)),
        const SizedBox(height: 24),
        KCard(
          child: Column(
            children: [
              for (var i = 0; i < steps.length; i++)
                _TimelineRow(label: steps[i], done: i == 0, current: i == 1, last: i == steps.length - 1),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => context.push('/provider/apply/details'),
          icon: const Icon(TablerIcons.file_description, size: 20),
          label: Text(t.applyViewDetails),
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.label, required this.done, required this.current, required this.last});

  final String label;
  final bool done;
  final bool current;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final color = done ? k.accent : (current ? k.info : k.lineStrong);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? k.accent : k.surface,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: done ? Icon(TablerIcons.check, size: 12, color: k.onAccent) : null,
                ),
                if (!last) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 2), color: done ? k.accent : k.line)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 18),
              child: Text(
                label,
                style: TextStyle(fontSize: 15, fontWeight: current ? FontWeight.w600 : FontWeight.w400, color: done || current ? k.ink : k.ink3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Rejected extends StatelessWidget {
  const _Rejected({required this.note});

  final String? note;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final app = pv.Provider.of<AppState>(context, listen: false);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(KSpace.screen, 16, KSpace.screen, 32),
      children: [
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(shape: BoxShape.circle, color: k.errorSoft),
            child: Icon(TablerIcons.file_x, size: 34, color: k.error),
          ),
        ),
        const SizedBox(height: 16),
        Text(t.applyRejectedHeading, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(t.applyRejectedBody, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.6, color: k.ink2)),
        if (note?.isNotEmpty == true) ...[
          const SizedBox(height: 20),
          _NoteCard(note: note!, tone: _Tone.error),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => openWhatsapp(app.supportWhatsapp),
          icon: const Icon(TablerIcons.brand_whatsapp, size: 20),
          label: Text(t.applyContactSupport),
        ),
        const SizedBox(height: 8),
        TextButton(onPressed: app.logout, child: Text(t.logout)),
      ],
    );
  }
}

enum _Tone { warning, error }

/// The reviewer's note, as the dashboard wrote it.
class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.tone});

  final String note;
  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final (bg, fg) = tone == _Tone.warning ? (k.warningSoft, k.warning) : (k.errorSoft, k.errorInk);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(KRadius.lg)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(TablerIcons.message_2, size: 20, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.applyReviewerNote, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: fg)),
                const SizedBox(height: 4),
                Text(note, style: TextStyle(fontSize: 15, height: 1.6, color: k.ink)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
