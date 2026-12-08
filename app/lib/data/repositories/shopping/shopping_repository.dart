import '../../../domain/models/shopping_item.dart';

/// The shared shopping list of a house.
abstract class ShoppingRepository {
  /// The items of the house, oldest first, updated live.
  Stream<List<ShoppingItem>> watchItems(String houseId);

  Future<void> addItem(ShoppingItem item);

  /// Marks the item as bought by [memberId], or as not bought.
  Future<void> toggleBought(
    String houseId,
    String itemId,
    String memberId,
    bool bought,
  );

  Future<void> deleteItem(String houseId, String itemId);
}
