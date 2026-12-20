import '../domain/entities.dart';

const List<ShoppingItem> sampleShoppingItems = [
  ShoppingItem(
    id: 's1',
    name: 'Fettuccine',
    quantity: '400 g',
    fromRecipe: true,
  ),
  ShoppingItem(id: 's2', name: 'Parmesan', quantity: '1 cup', fromRecipe: true),
  ShoppingItem(id: 's3', name: 'Eggs', quantity: '12 pcs'),
  ShoppingItem(id: 's4', name: 'Tomatoes', quantity: '1 kg'),
  ShoppingItem(id: 's5', name: 'Milk', quantity: '2 L', checked: true),
  ShoppingItem(id: 's6', name: 'Butter', quantity: '2 pcs', checked: true),
  ShoppingItem(id: 's7', name: 'Yoghurt', quantity: '400 g', checked: true),
];
