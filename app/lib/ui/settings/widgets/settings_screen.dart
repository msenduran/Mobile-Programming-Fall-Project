import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/session_view_model.dart';
import '../../house/widgets/invite_code_card.dart';

/// The house, its invite code and members, and signing out.
///
/// Each member uses their own phone, so housemates are not added here: they
/// join from their phone with the invite code shown on this screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = context.watch<SessionViewModel>();
    final house = session.house;

    // Right after signing out there is no house any more; the first route is
    // already showing the sign in screen behind this one.
    if (house == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _SectionTitle(l10n.settingsHouseSection),
          ListTile(
            leading: const Icon(Icons.home),
            title: Text(house.name),
            subtitle: Text(l10n.inviteCodeLabel),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: InviteCodeCard(inviteCode: house.inviteCode),
          ),
          const SizedBox(height: 16),
          _SectionTitle(l10n.settingsMembersSection),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(l10n.membersHint, style: theme.textTheme.bodySmall),
          ),
          for (final member in session.members)
            ListTile(
              leading: CircleAvatar(
                child: Text(member.name.characters.first.toUpperCase()),
              ),
              title: Text(
                member.id == session.currentMember?.id
                    ? l10n.memberYou(member.name)
                    : member.name,
              ),
            ),
          const Divider(height: 32),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text(
              l10n.signOutButton,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutButton),
        content: Text(l10n.signOutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.signOutButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final session = context.read<SessionViewModel>();
    Navigator.popUntil(context, (route) => route.isFirst);
    await session.signOut();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
