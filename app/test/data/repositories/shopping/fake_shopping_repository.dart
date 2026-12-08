import 'dart:async';

import 'package:ogrenci_evim/data/repositories/shopping/shopping_repository.dart';
import 'package:ogrenci_evim/domain/models/shopping_item.dart';

class FakeShoppingRepository implements ShoppingRepository {
  final _items = <ShoppingItem>[];
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<ShoppingItem>> watchItems(String houseId) async* {
    yield _items.where((item) => item.houseId == houseId).toList();
    yield* _changes.stream.map(
      (_) => _items.where((item) => item.houseId == houseId).toList(),
    );
  }

  @override
  Future<void> addItem(ShoppingItem item) async {
    _items.add(item);
    _changes.add(null);
  }

  @override
  Future<void> toggleBought(
    String houseId,
    String itemId,
    String memberId,
    bool bought,
  ) async {
    final index = _items.indexWhere(
      (i) => i.houseId == houseId && i.id == itemId,
    );
    if (index < 0) return;
    final item = _items[index];
    _items[index] = ShoppingItem(
      id: item.id,
      houseId: item.houseId,
      name: item.name,
      addedBy: item.addedBy,
      createdAt: item.createdAt,
      boughtBy: bought ? memberId : null,
    );
    _changes.add(null);
  }

  @override
  Future<void> deleteItem(
    String houseId,
    String itemId, {
    bool onlyIfBought = false,
  }) async {
    _items.removeWhere(
      (i) =>
          i.houseId == houseId &&
          i.id == itemId &&
          (!onlyIfBought || i.boughtBy != null),
    );
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}
