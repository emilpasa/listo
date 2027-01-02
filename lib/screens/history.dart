import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import 'common.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final trips = store.trips;
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.t('history'))),
      body: trips.isEmpty
          ? EmptyState(icon: Icons.history, text: context.t('history.empty'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final trip in trips)
                  Card(
                    child: ExpansionTile(
                      key: PageStorageKey(trip.id),
                      shape: const Border(),
                      title: Text('${dates.formatMediumDate(trip.date)} · '
                          '${trip.store.isEmpty ? context.t('cat.other') : trip.store}'),
                      subtitle: Text(trip.total?.format() ??
                          context.t('history.nototal')),
                      children: [
                        for (final item in trip.items)
                          ListTile(
                            dense: true,
                            title: Text(item.name),
                            trailing: Text('${formatQuantity(item.quantity)} '
                                '${context.t('unit.${item.unit.name}')}'),
                          ),
                        TextButton.icon(
                          icon: const Icon(Icons.delete_outline),
                          label: Text(context.t('delete')),
                          onPressed: () async {
                            final ok = await confirm(
                              context,
                              context.t('history.delete'),
                              action: context.t('delete'),
                            );
                            if (ok) store.deleteTrip(trip.id);
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
