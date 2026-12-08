import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/shopping/shopping_repository.dart';
import '../../../domain/models/shopping_item.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/session_view_model.dart';
import '../view_models/shopping_view_model.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    if (!session.hasHouse) return const Scaffold();
    final houseId = session.house!.id;
    final memberId = session.currentMember!.id;
    return ChangeNotifierProvider(
      key: ValueKey('$houseId/$memberId'),
      create: (context) => ShoppingViewModel(
        context.read<ShoppingRepository>(),
        houseId: houseId,
        memberId: memberId,
      ),
      child: const _ShoppingView(),
    );
  }
}

class _ShoppingView extends StatefulWidget {
  const _ShoppingView();
  @override
  State<_ShoppingView> createState() => _ShoppingViewState();
}

class _ShoppingViewState extends State<_ShoppingView> {
  final _controller = TextEditingController();

  Future<bool> _run(Future<void> Function() operation) async {
    try {
      await operation();
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).genericError)),
        );
      }
      return false;
    }
  }

  Future<void> _add(ShoppingViewModel model) async {
    if (model.isBusy || _controller.text.trim().isEmpty) return;
    if (await _run(() => model.add(_controller.text)) && mounted) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = context.watch<ShoppingViewModel>();
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.shoppingTitle),
        actions: [
          IconButton(
            tooltip: l10n.shoppingClearBought,
            icon: const Icon(Icons.cleaning_services_outlined),
            onPressed:
                model.isBusy ||
                    !model.items.any((item) => item.boughtBy != null)
                ? null
                : () => _run(model.clearBought),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    maxLength: ShoppingItem.maxNameLength,
                    enabled: !model.isBusy,
                    decoration: InputDecoration(
                      labelText: l10n.shoppingItemName,
                    ),
                    onSubmitted: (_) => _add(model),
                  ),
                ),
                IconButton(
                  tooltip: l10n.shoppingAdd,
                  onPressed: model.isBusy ? null : () => _add(model),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          if (model.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (model.hasError)
            Expanded(child: Center(child: Text(l10n.genericError)))
          else if (model.items.isEmpty)
            Expanded(child: Center(child: Text(l10n.shoppingEmpty)))
          else
            Expanded(
              child: ListView.builder(
                itemCount: model.items.length,
                itemBuilder: (context, index) {
                  final item = model.items[index];
                  final bought = item.boughtBy != null;
                  return Dismissible(
                    key: ValueKey(item.id),
                    direction: model.isBusy
                        ? DismissDirection.none
                        : DismissDirection.endToStart,
                    background: Container(
                      color: colors.errorContainer,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.all(16),
                      child: Icon(Icons.delete, color: colors.onErrorContainer),
                    ),
                    confirmDismiss: (_) async {
                      await _run(() => model.remove(item));
                      // The repository stream removes the row, not Dismissible.
                      return false;
                    },
                    child: CheckboxListTile(
                      title: Text(
                        item.name,
                        style: bought
                            ? TextStyle(
                                color: colors.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              )
                            : null,
                      ),
                      value: bought,
                      onChanged: model.isBusy
                          ? null
                          : (value) => _run(() => model.toggle(item, value!)),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
