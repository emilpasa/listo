import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listo/main.dart';
import 'package:listo/store.dart';

void main() {
  testWidgets('a product can be added from the list screen', (tester) async {
    final store = AppStore(MemoryStorage())..setLanguage('en');
    await tester.pumpWidget(ListoApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-item')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('item-name')), 'Milk');
    await tester.tap(find.byKey(const Key('item-save')));
    await tester.pumpAndSettle();

    expect(find.text('Milk'), findsOneWidget);
    expect(store.items.single.name, 'Milk');
  });

  testWidgets('every tab opens in Azerbaijani', (tester) async {
    final store = AppStore(MemoryStorage())..setLanguage('az');
    await tester.pumpWidget(ListoApp(store: store));
    await tester.pumpAndSettle();

    for (final icon in [
      Icons.checklist_outlined,
      Icons.storefront_outlined,
      Icons.auto_awesome_outlined,
      Icons.person_outline,
    ]) {
      await tester.tap(find.byIcon(icon));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
