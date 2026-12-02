import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/house/house_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/session_view_model.dart';
import '../../core/validators.dart';
import 'invite_code_card.dart';

/// Form to create a new house: the house name and the user's own name.
///
/// After saving, the invite code is shown so it can be shared, then the app
/// goes back to the first route, which now shows the home screen.
class CreateHouseScreen extends StatefulWidget {
  const CreateHouseScreen({super.key});

  @override
  State<CreateHouseScreen> createState() => _CreateHouseScreenState();
}

class _CreateHouseScreenState extends State<CreateHouseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _houseName = TextEditingController();
  final _memberName = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _houseName.dispose();
    _memberName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final l10n = AppLocalizations.of(context);
    try {
      final house = await context.read<SessionViewModel>().createHouse(
        _houseName.text,
        _memberName.text,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text(l10n.houseCreatedTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.houseCreatedMessage),
              const SizedBox(height: 12),
              InviteCodeCard(inviteCode: house.inviteCode),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.continueButton),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.popUntil(context, (route) => route.isFirst);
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
      appBar: AppBar(title: Text(l10n.createHouseTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _houseName,
              decoration: InputDecoration(
                labelText: l10n.houseNameLabel,
                hintText: l10n.houseNameHint,
              ),
              textInputAction: TextInputAction.next,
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
              child: Text(l10n.createHouseButton),
            ),
          ],
        ),
      ),
    );
  }
}
