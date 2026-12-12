import 'package:flutter_test/flutter_test.dart';
import 'package:stashpot/core/utils/category_guess.dart';
import 'package:stashpot/models/food_id_result.dart';
import 'package:stashpot/models/inventory_item.dart';
import 'package:stashpot/models/shopping_item.dart';

void main() {
  group('Fruit + Vegetable merged into Produce', () {
    test('old stored values read back as produce', () {
      expect(parseItemCategory('fruit'), ItemCategory.produce);
      expect(parseItemCategory('vegetable'), ItemCategory.produce);
      expect(parseItemCategory('Vegetables'), ItemCategory.produce);
      expect(parseItemCategory('produce'), ItemCategory.produce);
    });

    test('other values unchanged, unknown falls back', () {
      expect(parseItemCategory('meat'), ItemCategory.meat);
      expect(parseItemCategory('personalcare'), ItemCategory.personalCare);
      expect(parseItemCategory('personalCare'), ItemCategory.personalCare);
      expect(parseItemCategory(null), ItemCategory.other);
      expect(parseItemCategory('nonsense'), ItemCategory.other);
      expect(parseItemCategory('', fallback: ItemCategory.pantry),
          ItemCategory.pantry);
    });

    test('picker offers Produce, not Fruit/Vegetable', () {
      expect(kPickableCategories, contains(ItemCategory.produce));
      expect(kPickableCategories, isNot(contains(ItemCategory.fruit)));
      expect(kPickableCategories, isNot(contains(ItemCategory.vegetable)));
    });

    test('name guess lands on produce', () {
      expect(guessCategory('Bananas'), ItemCategory.produce);
      expect(guessCategory('Baby spinach'), ItemCategory.produce);
      expect(guessCategory('香蕉'), ItemCategory.produce);
      expect(guessCategory('高麗菜'), ItemCategory.produce);
    });

    test('photo-identify "fruit" answer maps to produce', () {
      final r = FoodIdResult.fromJson(
          {'name': 'Apple', 'category': 'fruit', 'confidence': 0.9});
      expect(r.category, ItemCategory.produce);
    });
  });

  test('Running Low prefill drops expiry but keeps the rest', () {
    final inv = InventoryItem(
      id: 'i1',
      name: 'Milk',
      category: ItemCategory.dairy,
      quantity: 2,
      unit: 'L',
      location: 'fridge',
      store: 'Costco',
      expiryDate: DateTime(2020, 1, 1),
      addedAt: DateTime(2020, 1, 1),
      addedBy: 'u1',
    );
    final card = ShoppingItem.fromInventory(inv,
            id: '', quantity: inv.quantity, addedBy: 'u1')
        .withoutExpiry();
    expect(card.expiryDate, isNull);
    expect(card.store, 'Costco');
    expect(card.unit, 'L');
    expect(card.location, 'fridge');
    expect(card.category, ItemCategory.dairy);
  });
}
