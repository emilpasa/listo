import 'package:flutter/material.dart';

import '../l10n.dart';
import 'dialogs.dart';

class StoresScreen extends StatelessWidget {
  const StoresScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(context.t('nav.stores'))),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(context.t('stores.note')),
            const SizedBox(height: 8),
            for (final name in supermarkets)
              Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(name[0])),
                  title: Text(name),
                  subtitle: Text(context.t('stores.nodata')),
                ),
              ),
          ],
        ),
      );
}
