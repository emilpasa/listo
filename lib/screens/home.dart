import 'package:flutter/material.dart';

import '../data/ideas.dart';
import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import 'common.dart';
import 'history.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenList, required this.onOpenAi});

  final VoidCallback onOpenList;
  final VoidCallback onOpenAi;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final greeting = context.t(now.hour >= 5 && now.hour < 12
        ? 'greet.morning'
        : now.hour >= 12 && now.hour < 18
            ? 'greet.day'
            : 'greet.evening');
    final done = store.items.where((e) => e.purchased).length;
    final left = store.items.length - done;
    final idea = ideaFor(now);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            store.userName.isEmpty ? greeting : '$greeting, ${store.userName}',
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(context.t('slogan')),
          const SizedBox(height: 12),
          Card(
            color: navy,
            child: InkWell(
              onTap: () => _openIdea(context, idea),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white),
                  child: Row(
                    children: [
                      Text(idea.emoji, style: const TextStyle(fontSize: 44)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.t('home.idea')),
                            Text(
                              idea.title(context.lang),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(context.t('home.sample'),
                                style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _Tile(
            icon: Icons.auto_awesome,
            title: context.t('home.ai'),
            value: context.t('home.ai.sub'),
            onTap: onOpenAi,
          ),
          _Tile(
            icon: Icons.shopping_basket,
            title: context.t('home.list'),
            value: '$left ${context.t('home.left')} · '
                '$done ${context.t('home.done')}',
            onTap: onOpenList,
          ),
          _Tile(
            icon: Icons.payments,
            title: context.t('home.total'),
            value: formatTotals(store.basketTotals, store.currency),
            note: store.unpricedCount == 0
                ? null
                : '${store.unpricedCount} ${context.t('home.unpriced')}',
            onTap: onOpenList,
          ),
          _Tile(
            icon: Icons.storefront,
            title: context.t('home.cheapest'),
            value: context.t('home.cheapest.none'),
          ),
          _Tile(
            icon: Icons.bar_chart,
            title: context.t('home.spent'),
            value: formatTotals(store.monthlySpending(now), store.currency),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
            ),
          ),
          _Tile(
            icon: Icons.savings,
            title: context.t('home.savings'),
            value: context.t('home.savings.none'),
          ),
        ],
      ),
    );
  }

  Future<void> _openIdea(BuildContext context, FoodIdea idea) async {
    final store = StoreScope.of(context);
    final lang = context.lang;
    final lines = idea.ingredients
        .map((i) => '• ${i.name(lang)}: ${formatQuantity(i.quantity)} '
            '${context.t('unit.${i.unit.name}')}')
        .join('\n');
    final ok = await confirm(
      context,
      '${idea.title(lang)}\n\n$lines\n\n${context.t('idea.ask')}',
      action: context.t('idea.add'),
    );
    if (!ok || !context.mounted) return;
    store.addItems([
      for (final i in idea.ingredients)
        Item(
          id: store.newId(),
          name: i.name(lang),
          quantity: i.quantity,
          unit: i.unit,
          category: i.category,
        ),
    ]);
    showMessage(context, context.t('idea.added'));
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.value,
    this.note,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          title: Text(title),
          subtitle: Text(note == null ? value : '$value\n$note'),
          trailing: onTap == null ? null : const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}
