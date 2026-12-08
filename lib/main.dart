import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import 'data/character_api.dart';
import 'data/notes_repository.dart';
import 'view_models/catalog_view_model.dart';
import 'view_models/notes_view_model.dart';
import 'views/catalog_tab.dart';
import 'views/notes_tab.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final databasePath = p.join(await getDatabasesPath(), 'multiverso.db');

  runApp(
    Provider<http.Client>(
      create: (_) => http.Client(),
      dispose: (_, client) => client.close(),
      child: DiarioApp(
        repository: NotesRepository(databaseFactory, databasePath),
      ),
    ),
  );
}

class DiarioApp extends StatelessWidget {
  const DiarioApp({super.key, required this.repository});

  final NotesRepository repository;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF8EDCC4);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) =>
              CatalogViewModel(CharacterApi(context.read<http.Client>()))
                ..search(''),
        ),
        ChangeNotifierProvider(
          create: (_) => NotesViewModel(repository)..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Diário do Multiverso',
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: seed,
            brightness: Brightness.dark,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        home: const _Home(),
      ),
    );
  }
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diário do Multiverso')),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: IndexedStack(
              index: _tab,
              sizing: StackFit.expand,
              children: const [CatalogTab(), NotesTab()],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) {
          FocusScope.of(context).unfocus();
          setState(() => _tab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks),
            label: 'Minhas fichas',
          ),
        ],
      ),
    );
  }
}
