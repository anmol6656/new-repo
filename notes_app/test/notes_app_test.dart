import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/models/note.dart';
import 'package:notes_app/services/notes_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Note', () {
    test('round-trips through JSON', () {
      final note = Note(
        id: '1',
        title: 'Groceries',
        body: 'Milk, eggs',
        updatedAt: DateTime.utc(2026, 12, 9),
      );
      final restored = Note.fromJson(note.toJson());
      expect(restored.id, note.id);
      expect(restored.title, note.title);
      expect(restored.body, note.body);
      expect(restored.updatedAt, note.updatedAt);
    });

    test('preview falls back for empty body', () {
      final note = Note(id: '1', title: 'T', body: '  ', updatedAt: DateTime.now());
      expect(note.preview, 'No additional text');
    });
  });

  group('NotesStore', () {
    late NotesStore store;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      store = NotesStore(SharedPreferencesAsync());
    });

    test('saves and loads a note', () async {
      await store.load();
      await store.saveNote(title: 'First', body: 'Hello');
      expect(store.notes, hasLength(1));
      expect(store.notes.first.title, 'First');

      final reloaded = NotesStore(SharedPreferencesAsync());
      await reloaded.load();
      expect(reloaded.notes.first.body, 'Hello');
    });

    test('edits an existing note and keeps single copy', () async {
      await store.load();
      await store.saveNote(title: 'A', body: '1');
      final id = store.notes.first.id;
      await store.saveNote(id: id, title: 'A2', body: '2');
      expect(store.notes, hasLength(1));
      expect(store.notes.first.title, 'A2');
    });

    test('deletes a note', () async {
      await store.load();
      await store.saveNote(title: 'A', body: '');
      final id = store.notes.first.id;
      await store.deleteNote(id);
      expect(store.notes, isEmpty);
    });

    test('keeps notes sorted newest first', () async {
      await store.load();
      await store.saveNote(title: 'old', body: '');
      await Future.delayed(const Duration(milliseconds: 5));
      await store.saveNote(title: 'new', body: '');
      expect(store.notes.first.title, 'new');
      expect(store.notes.last.title, 'old');
    });
  });
}
