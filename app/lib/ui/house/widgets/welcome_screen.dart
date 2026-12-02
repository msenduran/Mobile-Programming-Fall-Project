import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../routing/routes.dart';

/// Shown when this phone has no house yet: create a new one or join one.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.home_work, size: 80, color: theme.colorScheme.primary),
              const SizedBox(height: 24),
              Text(
                l10n.welcomeTitle,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.welcomeMessage,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              FilledButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, Routes.createHouse),
                icon: const Icon(Icons.add_home),
                label: Text(l10n.createHouseButton),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, Routes.joinHouse),
                icon: const Icon(Icons.vpn_key),
                label: Text(l10n.joinHouseButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
