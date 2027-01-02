import 'package:flutter/material.dart';

import '../l10n.dart';
import '../store.dart';
import 'common.dart';

class SavedListsScreen extends StatelessWidget {
  const SavedListsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final lists = store.savedLists;
    return Scaffold(
      appBar: AppBar(title: Text(context.t('list.saved'))),
      body: lists.isEmpty
          ? EmptyState(
              icon: Icons.collections_bookmark_outlined,
              text: context.t('list.saved.empty'),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final list in lists)
                  Card(
                    child: ListTile(
                      title: Text(list.name),
                      subtitle: Text(
                        list.items.map((e) => e.name).join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: context.t('list.use'),
                            icon: const Icon(Icons.playlist_add),
                            onPressed: () {
                              store.addItems(list.items);
                              showMessage(context, context.t('list.used'));
                            },
                          ),
                          IconButton(
                            tooltip: context.t('delete'),
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              final ok = await confirm(
                                context,
                                '${context.t('delete')}: ${list.name}?',
                                action: context.t('delete'),
                              );
                              if (ok) store.deleteSavedList(list.id);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
