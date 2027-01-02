/// Static sample food ideas for Stage 1. Stage 2 replaces these with AI recipes.
library;

import '../models.dart';

class Ingredient {
  const Ingredient(this.en, this.az, this.quantity, this.unit, this.category);

  final String en;
  final String az;
  final double quantity;
  final Unit unit;
  final Category category;

  String name(String lang) => lang == 'az' ? az : en;
}

class FoodIdea {
  const FoodIdea(this.emoji, this.en, this.az, this.ingredients);

  final String emoji;
  final String en;
  final String az;
  final List<Ingredient> ingredients;

  String title(String lang) => lang == 'az' ? az : en;
}

const _eggs = Ingredient('Eggs', 'Yumurta', 4, Unit.pcs, Category.dairy);
const _milk = Ingredient('Milk', 'Süd', 0.5, Unit.l, Category.dairy);
const _flour = Ingredient('Flour', 'Un', 300, Unit.g, Category.other);
const _tomato = Ingredient('Tomatoes', 'Pomidor', 0.5, Unit.kg, Category.vegetables);
const _cheese = Ingredient('Cheese', 'Pendir', 200, Unit.g, Category.dairy);

const foodIdeas = [
  FoodIdea('🍰', 'Simple sponge cake', 'Sadə biskvit tortu', [
    _eggs,
    _flour,
    Ingredient('Sugar', 'Şəkər', 150, Unit.g, Category.sweets),
  ]),
  FoodIdea('🍕', 'Homemade pizza', 'Ev pizzası', [
    _flour,
    _tomato,
    _cheese,
    Ingredient('Dry yeast', 'Quru maya', 1, Unit.pack, Category.bakery),
  ]),
  FoodIdea('🥞', 'Pancakes', 'Pankeyk', [_eggs, _milk, _flour]),
  FoodIdea('🍳', 'Tomato and egg skillet', 'Pomidor-yumurta', [
    _eggs,
    _tomato,
    Ingredient('Butter', 'Kərə yağı', 50, Unit.g, Category.dairy),
  ]),
  FoodIdea('🥗', 'Fresh salad', 'Təzə salat', [
    _tomato,
    _cheese,
    Ingredient('Cucumbers', 'Xiyar', 0.5, Unit.kg, Category.vegetables),
  ]),
];

/// A different idea each calendar day.
FoodIdea ideaFor(DateTime date) {
  final day = DateTime.utc(date.year, date.month, date.day)
      .difference(DateTime.utc(2026))
      .inDays;
  return foodIdeas[day % foodIdeas.length];
}
