import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import 'common.dart';
import 'dialogs.dart';
import 'history.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    Widget heading(String key) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Text(context.t(key),
              style: Theme.of(context).textTheme.titleSmall),
        );

    return Scaffold(
      appBar: AppBar(title: Text(context.t('nav.profile'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(context.t('field.yourname')),
              subtitle: store.userName.isEmpty ? null : Text(store.userName),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () async {
                final name = await showDialog<String>(
                  context: context,
                  builder: (_) =>
                      NameDialog(label: context.t('field.yourname')),
                );
                if (name != null) store.setUserName(name);
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: Text(context.t('history')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
              ),
            ),
          ),
          heading('profile.language'),
          Wrap(
            spacing: 8,
            children: [
              for (final (code, label) in [
                (null, context.t('profile.device')),
                ('az', 'Azərbaycanca'),
                ('en', 'English'),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: store.languageCode == code,
                  onSelected: (_) => store.setLanguage(code),
                ),
            ],
          ),
          heading('profile.currency'),
          Wrap(
            spacing: 8,
            children: [
              for (final c in Currency.values)
                ChoiceChip(
                  label: Text('${c.name.toUpperCase()} ${c.symbol}'),
                  selected: store.currency == c,
                  onSelected: (_) => store.setCurrency(c),
                ),
            ],
          ),
          heading('profile.theme'),
          Wrap(
            spacing: 8,
            children: [
              for (final m in ThemeMode.values)
                ChoiceChip(
                  label: Text(context.t('theme.${m.name}')),
                  selected: store.themeMode == m,
                  onSelected: (_) => store.setThemeMode(m),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(context.t('profile.local')),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.delete_forever_outlined),
            label: Text(context.t('profile.erase')),
            onPressed: () async {
              final ok = await confirm(
                context,
                context.t('profile.erase.ask'),
                action: context.t('delete'),
              );
              if (ok) store.eraseAll();
            },
          ),
        ],
      ),
    );
  }
}
