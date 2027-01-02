import 'package:flutter_test/flutter_test.dart';
import 'package:listo/l10n.dart';
import 'package:listo/models.dart';
import 'package:listo/store.dart';

Item item(String name, {double quantity = 1, Money? price}) =>
    Item(id: name, name: name, quantity: quantity, price: price);

void main() {
  late MemoryStorage storage;
  late AppStore store;

  setUp(() {
    storage = MemoryStorage();
    store = AppStore(storage);
  });

  test('items and settings survive a restart', () async {
    store.upsertItem(item('Milk', price: const Money(250, Currency.azn)));
    store.togglePurchased('Milk');
    store.setUserName('Aysel');
    await store.flush();

    final reopened = AppStore(storage);
    await reopened.load();
    expect(reopened.items.single.name, 'Milk');
    expect(reopened.items.single.purchased, isTrue);
    expect(reopened.items.single.price!.minor, 250);
    expect(reopened.userName, 'Aysel');
  });

  test('unreadable data is kept, not overwritten', () async {
    storage.data[AppStore.dataKey] = 'not json';
    await store.load();
    expect(store.items, isEmpty);
    expect(storage.data[AppStore.corruptKey], 'not json');
  });

  test('totals never mix currencies', () {
    store.upsertItem(item('a', price: const Money(100, Currency.azn)));
    store.upsertItem(item('b', price: const Money(200, Currency.usd)));
    store.upsertItem(item('c'));
    expect(store.basketTotals, {Currency.azn: 100, Currency.usd: 200});
    expect(store.unpricedCount, 1);
  });

  test('merging sums quantities and drops an incomplete price', () {
    store.upsertItem(item('Süd', price: const Money(200, Currency.azn)));
    store.addItems([item('süd', quantity: 2)]);
    expect(store.items.single.quantity, 3);
    expect(store.items.single.price, isNull);
  });

  test('finishing moves only purchased items to history', () {
    store.upsertItem(item('a'));
    store.upsertItem(item('b'));
    expect(store.finishShopping(store: 'Araz'), isFalse);
    store.togglePurchased('a');
    final date = DateTime(2026, 12, 31);
    expect(
      store.finishShopping(
          store: 'Araz',
          total: const Money(500, Currency.azn),
          date: date),
      isTrue,
    );
    expect(store.items.single.name, 'b');
    expect(store.trips.single.items.single.name, 'a');
    expect(store.monthlySpending(date), {Currency.azn: 500});
    expect(store.monthlySpending(DateTime(2027, 1)), isEmpty);
  });

  test('a saved list can be reused', () {
    store.upsertItem(item('Bread'));
    store.saveCurrentList('Weekly');
    store.removeItem('Bread');
    store.addItems(store.savedLists.single.items);
    expect(store.items.single.name, 'Bread');
  });

  test('money input parsing', () {
    expect(Money.parseMinor('3,50'), 350);
    expect(Money.parseMinor('0.1'), 10);
    expect(Money.parseMinor('-1'), isNull);
    expect(Money.parseMinor('NaN'), isNull);
    expect(Money.parseMinor('abc'), isNull);
  });

  test('both languages have the same keys', () {
    expect(translations['az']!.keys.toSet(), translations['en']!.keys.toSet());
  });
}
