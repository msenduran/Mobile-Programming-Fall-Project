import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/chore/chore_repository.dart';
import '../../../domain/models/chore.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/session_view_model.dart';
import '../view_models/chore_view_model.dart';

class ChoreScreen extends StatelessWidget {
  const ChoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    if (!session.hasHouse) return const Scaffold();
    final houseId = session.house!.id;
    final memberId = session.currentMember!.id;
    // A proxy provider: update runs after create and again whenever the
    // session changes, so the rotas follow members joining and leaving.
    return ChangeNotifierProxyProvider<SessionViewModel, ChoreViewModel>(
      key: ValueKey('$houseId/$memberId'),
      create: (context) => ChoreViewModel(
        context.read<ChoreRepository>(),
        houseId: houseId,
        memberId: memberId,
      ),
      update: (_, session, model) =>
          model!..updateMembers([for (final m in session.members) m.id]),
      child: const _ChoreView(),
    );
  }
}

class _ChoreView extends StatelessWidget {
  const _ChoreView();

  Future<void> _run(
    BuildContext context,
    Future<void> Function() operation,
  ) async {
    try {
      await operation();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).genericError)),
        );
      }
    }
  }

  Future<void> _add(BuildContext context, ChoreViewModel model) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddChoreDialog(),
    );
    if (name == null || !context.mounted) return;
    final members = context
        .read<SessionViewModel>()
        .members
        .map((m) => m.id)
        .toList();
    await _run(context, () => model.add(name, members));
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.choreDeleteTitle),
        content: Text(l10n.choreDeleteMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteButton),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = context.watch<ChoreViewModel>();
    final session = context.watch<SessionViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.choresTitle)),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.choreAdd,
        onPressed: model.isBusy ? null : () => _add(context, model),
        child: const Icon(Icons.add),
      ),
      body: model.isLoading
          ? const Center(child: CircularProgressIndicator())
          : model.hasError
          ? Center(child: Text(l10n.genericError))
          : model.chores.isEmpty
          ? Center(child: Text(l10n.choresEmpty))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: model.chores.length,
              itemBuilder: (context, index) {
                final chore = model.chores[index];
                final member = model.onDuty(chore);
                final done = model.done(chore);
                final active = session.members.any((m) => m.id == member);
                return Dismissible(
                  key: ValueKey(chore.id),
                  direction: model.isBusy
                      ? DismissDirection.none
                      : DismissDirection.endToStart,
                  background: Container(
                    color: Theme.of(context).colorScheme.errorContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.all(16),
                    child: Icon(
                      Icons.delete,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                  confirmDismiss: (_) async {
                    if (await _confirmDelete(context) && context.mounted) {
                      await _run(context, () => model.delete(chore));
                    }
                    // The stream removes the row, not Dismissible.
                    return false;
                  },
                  child: ListTile(
                    title: Text(chore.name),
                    subtitle: Text(
                      member == null
                          ? l10n.choreNoDuty
                          : '${l10n.choreThisWeek}: ${session.memberName(member)}'
                                '${active ? '' : ' (${l10n.choreMemberLeft})'}',
                    ),
                    trailing: done
                        ? Tooltip(
                            message: l10n.choreCompleted,
                            child: const Icon(Icons.check_circle_outline),
                          )
                        : model.canMarkDone(chore)
                        ? FilledButton(
                            onPressed: model.isBusy
                                ? null
                                : () => _run(
                                    context,
                                    () => model.markDone(chore),
                                  ),
                            child: Text(l10n.choreDone),
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }
}

class _AddChoreDialog extends StatefulWidget {
  const _AddChoreDialog();
  @override
  State<_AddChoreDialog> createState() => _AddChoreDialogState();
}

class _AddChoreDialogState extends State<_AddChoreDialog> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.choreAdd),
      content: TextField(
        controller: _controller,
        maxLength: Chore.maxNameLength,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.choreName),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: _controller.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, _controller.text.trim()),
          child: Text(l10n.choreAdd),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
