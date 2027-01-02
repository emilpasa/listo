import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n.dart';
import 'screens/shell.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore(PrefsStorage());
  await store.load();
  runApp(ListoApp(store: store));
}

class ListoApp extends StatelessWidget {
  const ListoApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) => MaterialApp(
          title: 'Listo',
          debugShowCheckedModeBanner: false,
          theme: listoTheme(Brightness.light),
          darkTheme: listoTheme(Brightness.dark),
          themeMode: store.themeMode,
          locale: store.languageCode == null
              ? null
              : Locale(store.languageCode!),
          supportedLocales: [for (final c in supportedLanguages) Locale(c)],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const Shell(),
        ),
      ),
    );
  }
}
