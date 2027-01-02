import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Storage is behind an interface so cloud sync can replace it in Stage 6.
abstract class Storage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class PrefsStorage implements Storage {
  @override
  Future<String?> read(String key) async =>
      (await SharedPreferences.getInstance()).getString(key);

  @override
  Future<void> write(String key, String value) async {
    final ok = await (await SharedPreferences.getInstance()).setString(key, value);
    if (!ok) throw StateError('Could not save data');
  }
}

class MemoryStorage implements Storage {
  final Map<String, String> data = {};

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

/// Lower-cases and folds the Azerbaijani dotted/dotless i for matching.
String normalize(String s) => s
    .trim()
    .replaceAll('İ', 'i')
    .replaceAll('I', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i');

class AppStore extends ChangeNotifier {
  AppStore(this._storage);

  static const dataKey = 'listo.data.v1';
  static const corruptKey = 'listo.data.corrupt';

  final Storage _storage;
  Future<void> _pendingSave = Future.value();
  int _idCounter = 0;

  List<Item> _items = [];
  List<SavedList> _saved = [];
  List<Trip> _trips = [];

  String userName = '';
  String? languageCode; // null = follow the device
  Currency currency = Currency.azn;
  ThemeMode themeMode = ThemeMode.system;
  bool saveFailed = false;

  List<Item> get items => List.unmodifiable(_items);
  List<SavedList> get savedLists => List.unmodifiable(_saved);
  List<Trip> get trips => List.unmodifiable(_trips);

  String newId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';

  Future<void> load() async {
    final raw = await _storage.read(dataKey);
    if (raw == null) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final items = (json['items'] as List)
          .map((e) => Item.fromJson(e as Map<String, dynamic>))
          .toList();
      final saved = (json['saved'] as List)
          .map((e) => SavedList.fromJson(e as Map<String, dynamic>))
          .toList();
      final trips = (json['trips'] as List)
          .map((e) => Trip.fromJson(e as Map<String, dynamic>))
          .toList();
      _items = items;
      _saved = saved;
      _trips = trips;
      userName = json['userName'] as String? ?? '';
      languageCode = json['language'] as String?;
      currency = enumByName(Currency.values, json['currency'], Currency.azn);
      themeMode = enumByName(ThemeMode.values, json['theme'], ThemeMode.system);
    } catch (e) {
      // Keep the unreadable data instead of overwriting it silently.
      debugPrint('Listo: stored data could not be read: $e');
      await _storage.write(corruptKey, raw);
    }
    notifyListeners();
  }

  /// Completes when every change made so far has been written.
  Future<void> flush() => _pendingSave;

  void _changed() {
    notifyListeners();
    final snapshot = jsonEncode({
      'items': _items.map((e) => e.toJson()).toList(),
      'saved': _saved.map((e) => e.toJson()).toList(),
      'trips': _trips.map((e) => e.toJson()).toList(),
      'userName': userName,
      'language': languageCode,
      'currency': currency.name,
      'theme': themeMode.name,
    });
    // Writes are chained so an older snapshot can never overwrite a newer one.
    _pendingSave = _pendingSave.then((_) async {
      try {
        await _storage.write(dataKey, snapshot);
        _setSaveFailed(false);
      } catch (e) {
        debugPrint('Listo: save failed: $e');
        _setSaveFailed(true);
      }
    });
  }

  void _setSaveFailed(bool value) {
    if (saveFailed == value) return;
    saveFailed = value;
    notifyListeners();
  }

  // Shopping list

  /// Adds a new item or replaces the one with the same id.
  void upsertItem(Item item) {
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i < 0) {
      _items.add(item);
    } else {
      _items[i] = item;
    }
    _changed();
  }

  void removeItem(String id) {
    _items.removeWhere((e) => e.id == id);
    _changed();
  }

  void togglePurchased(String id) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) return;
    _items[i] = _items[i].copyWith(purchased: !_items[i].purchased);
    _changed();
  }

  /// Adds items, merging with unpurchased lines of the same name and unit.
  void addItems(Iterable<Item> incoming) {
    for (final item in incoming) {
      final i = _items.indexWhere((e) =>
          !e.purchased &&
          e.unit == item.unit &&
          normalize(e.name) == normalize(item.name));
      if (i < 0) {
        _items.add(item.copyWith(id: newId(), purchased: false));
        continue;
      }
      final old = _items[i];
      final a = old.price;
      final b = item.price;
      // A line price covers the whole quantity, so if either part has no
      // comparable price the merged price is unknown.
      final price = a != null && b != null && a.currency == b.currency
          ? Money(a.minor + b.minor, a.currency)
          : null;
      _items[i] = Item(
        id: old.id,
        name: old.name,
        quantity: old.quantity + item.quantity,
        unit: old.unit,
        category: old.category,
        price: price,
      );
    }
    _changed();
  }

  Map<Currency, int> get basketTotals =>
      sumByCurrency(_items.where((e) => !e.purchased).map((e) => e.price));

  int get unpricedCount =>
      _items.where((e) => !e.purchased && e.price == null).length;

  // Saved lists

  void saveCurrentList(String name) {
    if (_items.isEmpty || name.trim().isEmpty) return;
    _saved.add(SavedList(
      id: newId(),
      name: name.trim(),
      items: _items.map((e) => e.copyWith(purchased: false)).toList(),
    ));
    _changed();
  }

  void deleteSavedList(String id) {
    _saved.removeWhere((e) => e.id == id);
    _changed();
  }

  // History

  /// Moves purchased items into history. Returns false if nothing was bought.
  bool finishShopping({required String store, Money? total, DateTime? date}) {
    final bought = _items.where((e) => e.purchased).toList();
    if (bought.isEmpty) return false;
    _trips.insert(
      0,
      Trip(
        id: newId(),
        date: date ?? DateTime.now(),
        store: store.trim(),
        items: bought,
        total: total,
      ),
    );
    _items.removeWhere((e) => e.purchased);
    _changed();
    return true;
  }

  void deleteTrip(String id) {
    _trips.removeWhere((e) => e.id == id);
    _changed();
  }

  Map<Currency, int> monthlySpending(DateTime month) => sumByCurrency(_trips
      .where((t) => t.date.year == month.year && t.date.month == month.month)
      .map((t) => t.total));

  // Settings

  void setUserName(String value) {
    userName = value.trim();
    _changed();
  }

  void setLanguage(String? code) {
    languageCode = code;
    _changed();
  }

  void setCurrency(Currency value) {
    currency = value;
    _changed();
  }

  void setThemeMode(ThemeMode value) {
    themeMode = value;
    _changed();
  }

  void eraseAll() {
    _items = [];
    _saved = [];
    _trips = [];
    userName = '';
    languageCode = null;
    currency = Currency.azn;
    themeMode = ThemeMode.system;
    _changed();
  }
}

class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);

  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
