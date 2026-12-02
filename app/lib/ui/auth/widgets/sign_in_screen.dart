import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/session_view_model.dart';
import '../../core/validators.dart';

/// Sign in with e-mail and password, or make a new account.
///
/// One screen for both: [_registering] switches the title, the button and
/// the link at the bottom. Which mode is open is short-lived UI state, so it
/// is kept in this widget's State.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _registering = false;
  bool _saving = false;

  /// Shown above the button when Firebase says no.
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final l10n = AppLocalizations.of(context);
    final session = context.read<SessionViewModel>();
    try {
      _registering
          ? await session.register(_email.text, _password.text)
          : await session.signIn(_email.text, _password.text);
      // On success the root screen shows the next screen by itself.
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = authErrorText(e.error, l10n);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(32),
            children: [
              const SizedBox(height: 48),
              Icon(Icons.home_work, size: 72, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                l10n.appTitle,
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _registering ? l10n.registerTitle : l10n.signInTitle,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _email,
                decoration: InputDecoration(labelText: l10n.emailLabel),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                validator: (value) => requiredField(value, l10n),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                decoration: InputDecoration(labelText: l10n.passwordLabel),
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: (value) => requiredField(value, l10n),
              ),
              const SizedBox(height: 16),
              if (_error case final error?)
                Text(error, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(
                  _registering ? l10n.registerButton : l10n.signInButton,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _saving
                    ? null
                    : () => setState(() {
                        _registering = !_registering;
                        _error = null;
                      }),
                child: Text(
                  _registering ? l10n.switchToSignIn : l10n.switchToRegister,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The message shown for each [AuthError].
String authErrorText(AuthError error, AppLocalizations l10n) => switch (error) {
  AuthError.invalidEmail => l10n.authInvalidEmail,
  AuthError.wrongCredentials => l10n.authWrongCredentials,
  AuthError.emailInUse => l10n.authEmailInUse,
  AuthError.weakPassword => l10n.authWeakPassword,
  AuthError.network => l10n.offlineError,
  AuthError.unknown => l10n.genericError,
};
