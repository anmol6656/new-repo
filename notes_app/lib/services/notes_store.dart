import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore(this._prefs);

  static const _storageKey = 'notes';

  final SharedPreferencesAsync _prefs;

  List<Note> _notes = [];
  bool _loaded = false;

  List<Note> get notes => List.unmodifiable(_notes);
  bool get loaded => _loaded;

  Future<void> load() async {
    final raw = await _prefs.getString(_storageKey);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _notes = list
          .map((e) => Note.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> saveNote({
    required String title,
    required String body,
    String? id,
  }) async {
    final now = DateTime.now();
    Note? existing;
    for (final n in _notes) {
      if (n.id == id) existing = n;
    }
    if (existing != null) {
      existing
        ..title = title
        ..body = body
        ..updatedAt = now;
    } else {
      _notes.add(Note(
        id: now.microsecondsSinceEpoch.toString(),
        title: title,
        body: body,
        updatedAt: now,
      ));
    }
    await _sortAndPersist();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _sortAndPersist();
  }

  Future<void> _sortAndPersist() async {
    _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await _prefs.setString(
      _storageKey,
      jsonEncode(_notes.map((n) => n.toJson()).toList()),
    );
    notifyListeners();
  }
}
