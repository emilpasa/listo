import 'package:flutter/material.dart';

import '../l10n.dart';
import '../store.dart';
import 'assistant.dart';
import 'home.dart';
import 'profile.dart';
import 'shopping_list.dart';
import 'stores.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  void _go(int index) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return Scaffold(
      body: Column(
        children: [
          if (store.saveFailed)
            SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                color: Theme.of(context).colorScheme.errorContainer,
                padding: const EdgeInsets.all(8),
                child: Text(context.t('err.save'), textAlign: TextAlign.center),
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: _index,
              children: [
                HomeScreen(onOpenList: () => _go(1), onOpenAi: () => _go(3)),
                const ShoppingListScreen(),
                const StoresScreen(),
                const AssistantScreen(),
                const ProfileScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: context.t('nav.home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.checklist_outlined),
            selectedIcon: const Icon(Icons.checklist),
            label: context.t('nav.list'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront),
            label: context.t('nav.stores'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_awesome_outlined),
            selectedIcon: const Icon(Icons.auto_awesome),
            label: context.t('nav.ai'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: context.t('nav.profile'),
          ),
        ],
      ),
    );
  }
}
