import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../data/repositories/house/house_repository.dart';
import '../../../domain/leave_check.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/format.dart';
import '../../core/session_view_model.dart';
import '../../core/app_settings_view_model.dart';
import '../../house/widgets/invite_code_card.dart';
import '../view_models/leave_house_view_model.dart';

/// The house, its invite code and members, leaving the house and signing
/// out.
///
/// Each member uses their own phone, so housemates are not added here: they
/// join from their phone with the invite code shown on this screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => LeaveHouseViewModel(
        context.read<BillRepository>(),
        context.read<SessionViewModel>(),
      ),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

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
          const _AppearanceSettings(),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.exit_to_app),
            title: Text(l10n.leaveHouseButton),
            enabled: !context.watch<LeaveHouseViewModel>().isBusy,
            onTap: () => _leaveHouse(context),
          ),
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

  /// First checks whether the member may leave. If not, says why; if so,
  /// asks once more, because the house disappears from this phone.
  Future<void> _leaveHouse(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<LeaveHouseViewModel>();
    final houseName = context.read<SessionViewModel>().house!.name;

    final check = await viewModel.check();
    if (!context.mounted) return;
    if (!check.canLeave) {
      await showDialog<void>(
        context: context,
        builder: (context) => _CannotLeaveDialog(check: check),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.leaveHouseTitle),
        content: Text(l10n.leaveHouseMessage(houseName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.leaveHouseButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await viewModel.leave();
      // The first route now shows the welcome screen.
      navigator.popUntil((route) => route.isFirst);
    } on OfflineException {
      messenger.showSnackBar(SnackBar(content: Text(l10n.offlineError)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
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

class _AppearanceSettings extends StatelessWidget {
  const _AppearanceSettings();

  Future<void> _choose<T>(
    BuildContext context,
    String title,
    T current,
    Map<T, String> choices,
    Future<void> Function(T) save,
  ) async {
    final selected = await showDialog<T>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(title),
        children: [
          for (final entry in choices.entries)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, entry.key),
              child: Row(
                children: [
                  Icon(
                    entry.key == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  const SizedBox(width: 12),
                  Text(entry.value),
                ],
              ),
            ),
        ],
      ),
    );
    if (selected == null || !context.mounted) return;
    try {
      await save(selected);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).genericError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsViewModel>();
    final l10n = AppLocalizations.of(context);
    final themes = {
      ThemeMode.system: l10n.settingsThemeSystem,
      ThemeMode.light: l10n.settingsThemeLight,
      ThemeMode.dark: l10n.settingsThemeDark,
    };
    final languages = {
      const Locale('tr'): l10n.settingsLanguageTurkish,
      const Locale('en'): l10n.settingsLanguageEnglish,
    };
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: Text(l10n.settingsTheme),
          subtitle: Text(themes[settings.themeMode]!),
          onTap: () => _choose(
            context,
            l10n.settingsTheme,
            settings.themeMode,
            themes,
            settings.setThemeMode,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: Text(l10n.settingsLanguage),
          subtitle: Text(languages[settings.locale]!),
          onTap: () => _choose(
            context,
            l10n.settingsLanguage,
            settings.locale,
            languages,
            settings.setLocale,
          ),
        ),
      ],
    );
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

/// Why the member can't leave yet: one line for everything that is still
/// open.
class _CannotLeaveDialog extends StatelessWidget {
  const _CannotLeaveDialog({required this.check});

  final LeaveCheck check;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final reasons = [
      if (check.owesKurus > 0)
        l10n.cannotLeaveOwes(formatKurus(check.owesKurus, locale)),
      if (check.owedKurus > 0)
        l10n.cannotLeaveOwed(formatKurus(check.owedKurus, locale)),
      if (check.unpaidBills > 0) l10n.cannotLeaveUnpaid(check.unpaidBills),
      if (check.monthlyBills > 0) l10n.cannotLeaveMonthly(check.monthlyBills),
    ];

    return AlertDialog(
      title: Text(l10n.cannotLeaveTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.cannotLeaveIntro),
          const SizedBox(height: 8),
          for (final reason in reasons)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('• $reason'),
            ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.okButton),
        ),
      ],
    );
  }
}
