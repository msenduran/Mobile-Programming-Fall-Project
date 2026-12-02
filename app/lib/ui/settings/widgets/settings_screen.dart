import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/session_view_model.dart';
import '../../core/validators.dart';
import '../../house/widgets/invite_code_card.dart';

/// House info and the member switch used in the phase 1 demo.
///
/// All housemates share one phone in phase 1, so tapping a member here makes
/// the app act as that member. In phase 2 each member uses their own phone.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = context.watch<SessionViewModel>();
    final house = session.house;

    // Right after "leave house" there is no house any more; the first route
    // is already showing the welcome screen behind this one.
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
            child: Text(
              l10n.switchMemberHint,
              style: theme.textTheme.bodySmall,
            ),
          ),
          for (final member in session.members)
            ListTile(
              leading: CircleAvatar(
                child: Text(member.name.characters.first.toUpperCase()),
              ),
              title: Text(member.name),
              trailing: member.id == session.currentMember?.id
                  ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
                  : null,
              selected: member.id == session.currentMember?.id,
              onTap: () => session.switchMember(member.id),
            ),
          ListTile(
            leading: const Icon(Icons.person_add),
            title: Text(l10n.addMemberButton),
            onTap: () => _addMember(context),
          ),
          const Divider(height: 32),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text(
              l10n.leaveHouseButton,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () => _leaveHouse(context),
          ),
        ],
      ),
    );
  }

  Future<void> _addMember(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const _AddMemberDialog(),
    );
    if (name == null || !context.mounted) return;
    await context.read<SessionViewModel>().addMember(name);
  }

  Future<void> _leaveHouse(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.leaveHouseButton),
        content: Text(l10n.leaveHouseMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.leaveButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final session = context.read<SessionViewModel>();
    Navigator.popUntil(context, (route) => route.isFirst);
    await session.leaveHouse();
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

/// Asks for a housemate's name. Returns the name, or null on cancel.
class _AddMemberDialog extends StatefulWidget {
  const _AddMemberDialog();

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _name.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.addMemberButton),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.memberNameLabel),
          onFieldSubmitted: (_) => _submit(),
          validator: (value) => requiredField(value, l10n),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.addButton)),
      ],
    );
  }
}
