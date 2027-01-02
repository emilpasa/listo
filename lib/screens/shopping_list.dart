import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import 'common.dart';
import 'dialogs.dart';
import 'item_editor.dart';
import 'saved_lists.dart';

enum _Status { all, toBuy, purchased }

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final _search = TextEditingController();
  _Status _status = _Status.all;
  Category? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Item item) {
    if (_status == _Status.toBuy && item.purchased) return false;
    if (_status == _Status.purchased && !item.purchased) return false;
    if (_category != null && item.category != _category) return false;
    return normalize(item.name).contains(normalize(_search.text));
  }

  void _edit([Item? item]) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => ItemEditor(item: item)),
    );
  }

  void _delete(AppStore store, Item item) {
    store.removeItem(item.id);
    showMessage(
      context,
      context.t('list.deleted'),
      action: SnackBarAction(
        label: context.t('undo'),
        onPressed: () => store.upsertItem(item),
      ),
    );
  }

  Future<void> _saveList(AppStore store) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameDialog(label: context.t('list.saved.name')),
    );
    if (name == null || !mounted) return;
    store.saveCurrentList(name);
    showMessage(context, context.t('list.saved.done'));
  }

  Future<void> _finish(AppStore store) async {
    final bought = store.items.where((e) => e.purchased).toList();
    if (bought.isEmpty) {
      showMessage(context, context.t('list.finish.none'));
      return;
    }
    // Suggest a total only when every bought item has a price in one currency.
    final totals = sumByCurrency(bought.map((e) => e.price));
    final complete =
        totals.length == 1 && bought.every((e) => e.price != null);
    final currency = complete ? totals.keys.first : store.currency;
    final result = await showDialog<FinishResult>(
      context: context,
      builder: (_) => FinishDialog(
        currency: currency,
        suggestedMinor: complete ? totals.values.first : null,
      ),
    );
    if (result == null) return;
    store.finishShopping(
      store: result.store,
      total: result.minor == null ? null : Money(result.minor!, currency),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final visible = store.items.where(_matches).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('nav.list')),
        actions: [
          IconButton(
            tooltip: context.t('list.save'),
            icon: const Icon(Icons.bookmark_add_outlined),
            onPressed: store.items.isEmpty ? null : () => _saveList(store),
          ),
          IconButton(
            tooltip: context.t('list.saved'),
            icon: const Icon(Icons.collections_bookmark_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => const SavedListsScreen()),
              );
            },
          ),
          IconButton(
            tooltip: context.t('list.finish'),
            icon: const Icon(Icons.shopping_cart_checkout),
            onPressed: () => _finish(store),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-item'),
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: Text(context.t('list.add')),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: context.t('list.search'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(_search.clear),
                      ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 8,
              children: [
                for (final s in _Status.values)
                  ChoiceChip(
                    label: Text(context.t(switch (s) {
                      _Status.all => 'list.all',
                      _Status.toBuy => 'list.tobuy',
                      _Status.purchased => 'list.purchased',
                    })),
                    selected: _status == s,
                    onSelected: (_) => setState(() => _status = s),
                  ),
                for (final c in Category.values)
                  FilterChip(
                    label: Text(context.t('cat.${c.name}')),
                    selected: _category == c,
                    onSelected: (on) =>
                        setState(() => _category = on ? c : null),
                  ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? EmptyState(
                    icon: Icons.shopping_basket_outlined,
                    text: context.t(
                        store.items.isEmpty ? 'list.empty' : 'list.nomatch'),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    children: [
                      for (final category in Category.values)
                        if (visible.any((e) => e.category == category)) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 12, left: 8),
                            child: Text(
                              context.t('cat.${category.name}'),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          for (final item in visible
                              .where((e) => e.category == category))
                            _ItemCard(
                              key: ValueKey(item.id),
                              item: item,
                              onToggle: () => store.togglePurchased(item.id),
                              onEdit: () => _edit(item),
                              onDelete: () => _delete(store, item),
                            ),
                        ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Item item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final price = item.price == null ? '' : ' · ${item.price!.format()}';
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: item.purchased,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          item.name,
          style: item.purchased
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: Text('${formatQuantity(item.quantity)} '
            '${context.t('unit.${item.unit.name}')}$price'),
        trailing: IconButton(
          tooltip: context.t('delete'),
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
        onTap: onEdit,
      ),
    );
  }
}
