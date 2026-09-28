import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../core/links.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/delete_account.dart';
import '../../widgets/phone_verify_sheet.dart';
import '../../theme/tokens.dart';
import '../../widgets/address_sheet.dart';
import '../../widgets/k_ui.dart';

/// 17 Me: avatar, name, phone and Edit; links to addresses, family, home
/// plan and session history; the language segmented control; and log out.
class MeScreen extends StatefulWidget {
  const MeScreen({super.key});

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (!app.isLoggedIn) return;
      app.loadAddresses();
      app.loadFamilyMembers();
      app.loadBookings();
      app.loadExerciseProgram();
    });
  }

  Future<void> _editName(AppState app) async {
    final t = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: app.hasDefaultName ? '' : app.userName);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.yourName),
        content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(hintText: t.fullName)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.cancelAction)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(t.save)),
        ],
      ),
    );
    final name = controller.text.trim();
    controller.dispose();
    if (ok == true && name.length >= 2) await app.updateName(name);
  }

  void _showAddresses() {
    showKSheet<void>(
      context,
      builder: (ctx) {
        final t = AppLocalizations.of(ctx)!;
        return pv.Consumer<AppState>(
          builder: (ctx, app, _) {
            final k = ctx.k;
            return KSheet(
              title: t.myAddresses,
              primary: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => showAddAddressSheet(ctx),
                icon: const Icon(TablerIcons.plus, size: 18),
                label: Text(t.addNewAddress),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (app.addresses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(t.noAddresses, style: TextStyle(color: k.ink2, fontSize: 15)),
                    ),
                  for (final a in app.addresses)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: k.line))),
                      child: Row(
                        children: [
                          Icon(TablerIcons.map_pin, size: 22, color: k.ink2),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.title.pick(app.lang), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
                                Text(a.detail.pick(app.lang), style: TextStyle(fontSize: 14, color: k.ink2)),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: t.remove,
                            icon: Icon(TablerIcons.trash, size: 20, color: k.ink3),
                            onPressed: () => app.deleteAddress(a.id),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final title = Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
      child: Text(t.myAccount, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 28)),
    );
    final language = [
      Text(t.language, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: k.ink2)),
      const SizedBox(height: 8),
      KSegmented<String>(
        height: 48,
        expand: true,
        segments: const [('ar', 'العربية'), ('en', 'English')],
        selected: app.lang,
        onChanged: app.setLanguage,
      ),
      const SizedBox(height: 24),
      Text(t.theme, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: k.ink2)),
      const SizedBox(height: 8),
      KSegmented<ThemeMode>(
        height: 48,
        expand: true,
        segments: [(ThemeMode.light, t.themeLight), (ThemeMode.dark, t.themeDark), (ThemeMode.system, t.themeSystem)],
        selected: app.themeMode,
        onChanged: app.setThemeMode,
      ),
    ];

    if (!app.isLoggedIn) {
      return Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: KSpace.screen),
            children: [
              title,
              KEmptyState(
                icon: TablerIcons.user,
                title: t.signIn,
                body: t.signInPrompt,
                actionLabel: t.signIn,
                onAction: () => context.go('/role'),
              ),
              const SizedBox(height: 16),
              ...language,
            ],
          ),
        ),
      );
    }

    final name = app.hasDefaultName ? t.addYourName : app.userName!;
    final planCount = app.homePlanExercisesForPatient.length;
    final sessions = app.upcomingBookings.length + app.pastBookings.length;
    final rows = [
      (TablerIcons.map_pin, t.addressesRow, '${app.addresses.length}', _showAddresses),
      (TablerIcons.users, t.family, '${app.familyMembers.length}', () => context.push('/family')),
      (TablerIcons.list_check, t.homePlanRow, planCount == 0 ? '' : t.exercisesCount(planCount), () => context.push('/program')),
      (TablerIcons.history, t.sessionHistory, '$sessions', () => context.go('/bookings')),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 0, KSpace.screen, 24),
          children: [
            title,
            Row(
              children: [
                KAvatar(initials: app.hasDefaultName ? '?' : initialsOf(name), size: 56, mine: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: k.ink)),
                      if (app.userPhone != null)
                        Text(app.userPhone!, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 15, color: k.ink2))
                      else
                        GestureDetector(
                          onTap: () => ensurePhoneVerified(context, PhoneVerifyReason.booking),
                          child: Text.rich(TextSpan(
                            style: TextStyle(fontSize: 14, color: k.ink2),
                            children: [
                              TextSpan(text: '${t.phoneNotAdded} · '),
                              TextSpan(text: t.addPhone, style: TextStyle(color: k.accent, fontWeight: FontWeight.w600)),
                            ],
                          )),
                        ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(44, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                  onPressed: () => _editName(app),
                  icon: const Icon(TablerIcons.pencil, size: 16),
                  label: Text(t.edit),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Group(
              children: [
                for (final r in rows) _LinkRow(icon: r.$1, label: r.$2, meta: r.$3, onTap: r.$4),
                _LinkRow(icon: TablerIcons.headset, label: t.supportChatRow, onTap: () => context.push('/support')),
                _LinkRow(icon: TablerIcons.brand_whatsapp, label: t.helpRow, subtitle: t.helpMeta, onTap: () => openWhatsapp(app.supportWhatsapp)),
              ],
            ),
            const SizedBox(height: 24),
            ...language,
            const SizedBox(height: 24),
            _Group(
              children: [
                _LinkRow(
                  icon: TablerIcons.logout,
                  label: t.logout,
                  destructive: true,
                  onTap: () async {
                    await app.logout();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.toastLoggedOut)));
                    context.go('/welcome');
                  },
                ),
                _LinkRow(
                  icon: TablerIcons.trash,
                  label: t.deleteAccount,
                  destructive: true,
                  onTap: () => confirmAndDeleteAccount(context),
                ),
              ],
            ),
          ],
        ),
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

/// A 56px settings row: a 22px `ink2` icon, the label, trailing meta and a
/// chevron. [destructive] (log out) uses `error` and has no chevron.
class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.icon, required this.label, required this.onTap, this.meta = '', this.subtitle, this.destructive = false});

  final IconData icon;
  final String label;
  final String meta;
  final String? subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final fg = destructive ? k.error : k.ink;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(icon, size: 22, color: destructive ? k.error : k.ink2),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 16, color: fg)),
                  if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 13, color: k.ink2)),
                ],
              ),
            ),
            if (meta.isNotEmpty) Text(meta, style: TextStyle(fontSize: 14, color: k.ink3)),
            if (!destructive) ...[
              const SizedBox(width: 8),
              Icon(kForwardIcon(context), size: 18, color: k.ink3),
            ],
          ],
        ),
      ),
    );
  }
}
