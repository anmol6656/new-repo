import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/editor_screen.dart';
import 'screens/home_screen.dart';
import 'services/notes_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = NotesStore(SharedPreferencesAsync());
  await store.load();
  runApp(NotesApp(store: store));
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key, required this.store});

  final NotesStore store;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF6750A4);
    return MaterialApp(
      title: 'Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: NotesHome(store: store),
    );
  }
}

class NotesHome extends StatefulWidget {
  const NotesHome({super.key, required this.store});

  final NotesStore store;

  @override
  State<NotesHome> createState() => _NotesHomeState();
}

class _NotesHomeState extends State<NotesHome> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    widget.store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    widget.store.removeListener(_onStoreChanged);
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _openEditor(String? noteId) async {
    final note = widget.store.notes
        .where((n) => n.id == noteId)
        .firstOrNull;
    final result = await Navigator.of(context).push<EditorResult>(
      MaterialPageRoute(builder: (_) => EditorScreen(note: note)),
    );
    if (result == null) return;
    switch (result.action) {
      case EditorAction.save:
        await widget.store.saveNote(
          id: note?.id,
          title: result.title,
          body: result.body,
        );
      case EditorAction.delete:
        if (note != null) await widget.store.deleteNote(note.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      notes: widget.store.notes,
      query: _query,
      onQueryChanged: (q) => setState(() => _query = q),
      onOpen: (note) => _openEditor(note.id),
      onCreate: () => _openEditor(null),
    );
  }
}
