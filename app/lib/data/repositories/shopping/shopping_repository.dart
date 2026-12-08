import '../../../domain/models/shopping_item.dart';

abstract class ShoppingRepository {
  Stream<List<ShoppingItem>> watchItems(String houseId);
  Future<void> addItem(ShoppingItem item);
  Future<void> toggleBought(
    String houseId,
    String itemId,
    String memberId,
    bool bought,
  );
  Future<void> deleteItem(
    String houseId,
    String itemId, {
    bool onlyIfBought = false,
  });
}
