/// Plain data models. Money is stored as integer minor units (qəpik / cents)
/// together with its currency, so amounts are never silently re-labelled.
library;

enum Category {
  fruits,
  vegetables,
  meat,
  dairy,
  bakery,
  drinks,
  sweets,
  cleaning,
  household,
  other,
}

enum Unit { pcs, kg, g, l, ml, pack }

enum Currency {
  azn('₼'),
  usd(r'$'),
  eur('€');

  const Currency(this.symbol);
  final String symbol;
}

T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

class Money {
  const Money(this.minor, this.currency);

  final int minor;
  final Currency currency;

  String format() => '${(minor / 100).toStringAsFixed(2)} ${currency.symbol}';

  /// Accepts "3", "3.5" or "3,50". Returns null for anything else.
  static int? parseMinor(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    if (value == null || !value.isFinite || value < 0 || value > 1000000) {
      return null;
    }
    return (value * 100).round();
  }

  Map<String, dynamic> toJson() => {'minor': minor, 'currency': currency.name};

  static Money? fromJson(Object? json) {
    if (json is! Map) return null;
    return Money(
      json['minor'] as int,
      enumByName(Currency.values, json['currency'], Currency.azn),
    );
  }
}

/// One total per currency. Different currencies are never added together.
Map<Currency, int> sumByCurrency(Iterable<Money?> amounts) {
  final totals = <Currency, int>{};
  for (final m in amounts) {
    if (m == null) continue;
    totals[m.currency] = (totals[m.currency] ?? 0) + m.minor;
  }
  return totals;
}

String formatTotals(Map<Currency, int> totals, Currency fallback) {
  if (totals.isEmpty) return Money(0, fallback).format();
  return totals.entries.map((e) => Money(e.value, e.key).format()).join(' + ');
}

String formatQuantity(double q) {
  if (q == q.roundToDouble()) return q.toInt().toString();
  return q.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
}

class Item {
  const Item({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.unit = Unit.pcs,
    this.category = Category.other,
    this.purchased = false,
    this.price,
  });

  final String id;
  final String name;
  final double quantity;
  final Unit unit;
  final Category category;
  final bool purchased;

  /// Price of the whole line (all of [quantity]), as entered by the user.
  final Money? price;

  Item copyWith({String? id, bool? purchased}) => Item(
        id: id ?? this.id,
        name: name,
        quantity: quantity,
        unit: unit,
        category: category,
        purchased: purchased ?? this.purchased,
        price: price,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'quantity': quantity,
        'unit': unit.name,
        'category': category.name,
        'purchased': purchased,
        'price': price?.toJson(),
      };

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        id: json['id'] as String,
        name: json['name'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        unit: enumByName(Unit.values, json['unit'], Unit.pcs),
        category: enumByName(Category.values, json['category'], Category.other),
        purchased: json['purchased'] as bool? ?? false,
        price: Money.fromJson(json['price']),
      );
}

List<Item> _itemsFromJson(Object? json) => (json as List? ?? const [])
    .map((e) => Item.fromJson(e as Map<String, dynamic>))
    .toList();

class SavedList {
  const SavedList({required this.id, required this.name, required this.items});

  final String id;
  final String name;
  final List<Item> items;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory SavedList.fromJson(Map<String, dynamic> json) => SavedList(
        id: json['id'] as String,
        name: json['name'] as String,
        items: _itemsFromJson(json['items']),
      );
}

class Trip {
  const Trip({
    required this.id,
    required this.date,
    required this.store,
    required this.items,
    this.total,
  });

  final String id;
  final DateTime date;
  final String store;
  final List<Item> items;
  final Money? total;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'store': store,
        'items': items.map((e) => e.toJson()).toList(),
        'total': total?.toJson(),
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        store: json['store'] as String? ?? '',
        items: _itemsFromJson(json['items']),
        total: Money.fromJson(json['total']),
      );
}
