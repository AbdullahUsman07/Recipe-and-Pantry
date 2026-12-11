import '../sample_data.dart';

abstract class ShoppingRepository {
  Stream<List<ShoppingItem>> watchAll();
  Future<void> add(String name, {String quantity = '1 pc', bool fromRecipe = false});
  Future<void> addMissingIngredients(List<(String name, String qty)> missing);
  Future<void> toggle(ShoppingItem item);
  Future<void> removeChecked();
}