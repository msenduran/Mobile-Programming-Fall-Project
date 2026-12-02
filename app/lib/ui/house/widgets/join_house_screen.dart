import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/house/house_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/session_view_model.dart';
import '../../core/validators.dart';

/// Form to join an existing house with its invite code.
class JoinHouseScreen extends StatefulWidget {
  const JoinHouseScreen({super.key});

  @override
  State<JoinHouseScreen> createState() => _JoinHouseScreenState();
}

class _JoinHouseScreenState extends State<JoinHouseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _inviteCode = TextEditingController();
  final _memberName = TextEditingController();
  bool _saving = false;

  /// Shown under the code field when no house has the code. Cleared as soon
  /// as the user changes the code.
  String? _codeError;

  @override
  void dispose() {
    _inviteCode.dispose();
    _memberName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _codeError = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final l10n = AppLocalizations.of(context);
    try {
      await context.read<SessionViewModel>().joinHouse(
        _inviteCode.text,
        _memberName.text,
      );
      if (!mounted) return;
      Navigator.popUntil(context, (route) => route.isFirst);
    } on InviteCodeNotFoundException {
      setState(() {
        _saving = false;
        _codeError = l10n.inviteCodeNotFound;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final message = e is OfflineException
          ? l10n.offlineError
          : l10n.genericError;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.joinHouseTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _inviteCode,
              decoration: InputDecoration(
                labelText: l10n.inviteCodeLabel,
                hintText: l10n.inviteCodeHint,
                errorText: _codeError,
              ),
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_codeError != null) setState(() => _codeError = null);
              },
              validator: (value) => requiredField(value, l10n),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _memberName,
              decoration: InputDecoration(labelText: l10n.yourNameLabel),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: (value) => requiredField(value, l10n),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(l10n.joinHouseButton),
            ),
          ],
        ),
      ),
    );
  }
}
