import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/shopping/shopping_repository.dart';
import '../../../domain/models/shopping_item.dart';
import '../../../utils/id.dart';

class ShoppingViewModel extends ChangeNotifier {
  ShoppingViewModel(
    this._repository, {
    required this.houseId,
    required this.memberId,
  }) {
    _subscription = _repository
        .watchItems(houseId)
        .listen(
          (items) {
            _items = [...items]
              ..sort((a, b) {
                if ((a.boughtBy == null) != (b.boughtBy == null)) {
                  return a.boughtBy == null ? -1 : 1;
                }
                final date = a.createdAt.compareTo(b.createdAt);
                return date == 0 ? a.id.compareTo(b.id) : date;
              });
            isLoading = false;
            hasError = false;
            notifyListeners();
          },
          onError: (Object error) {
            _items = [];
            isLoading = false;
            hasError = true;
            notifyListeners();
          },
        );
  }

  final ShoppingRepository _repository;
  final String houseId;
  final String memberId;
  late final StreamSubscription<List<ShoppingItem>> _subscription;
  List<ShoppingItem> _items = [];
  List<ShoppingItem> get items => List.unmodifiable(_items);
  bool isLoading = true;
  bool hasError = false;
  bool isBusy = false;
  bool _disposed = false;

  Future<void> _perform(Future<void> Function() operation) async {
    if (isBusy) return;
    isBusy = true;
    notifyListeners();
    try {
      await operation();
    } finally {
      isBusy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> add(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > ShoppingItem.maxNameLength) return;
    await _perform(
      () => _repository.addItem(
        ShoppingItem(
          id: newId(),
          houseId: houseId,
          name: trimmed,
          addedBy: memberId,
          createdAt: DateTime.now().toUtc(),
        ),
      ),
    );
  }

  Future<void> toggle(ShoppingItem item, bool bought) => _perform(
    () => _repository.toggleBought(houseId, item.id, memberId, bought),
  );

  Future<void> remove(ShoppingItem item) =>
      _perform(() => _repository.deleteItem(houseId, item.id));

  Future<void> clearBought() => _perform(() async {
    for (final item in _items.where((item) => item.boughtBy != null).toList()) {
      await _repository.deleteItem(houseId, item.id, onlyIfBought: true);
    }
  });

  @override
  void dispose() {
    _disposed = true;
    _subscription.cancel();
    super.dispose();
  }
}
