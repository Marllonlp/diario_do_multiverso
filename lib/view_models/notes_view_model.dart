import 'package:flutter/foundation.dart';

import '../data/notes_repository.dart';
import '../models/character_note.dart';

class NotesViewModel extends ChangeNotifier {
  NotesViewModel(this._repository);

  final NotesRepository _repository;
  List<CharacterNote> _notes = const [];
  bool _loading = false;
  bool _disposed = false;
  String? _error;

  List<CharacterNote> get notes => _notes;
  bool get loading => _loading;
  String? get error => _error;

  CharacterNote? noteFor(int characterId) {
    for (final note in _notes) {
      if (note.characterId == characterId) return note;
    }
    return null;
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _notes = List.unmodifiable(await _repository.listNotes());
    } catch (_) {
      _error = 'Não foi possível carregar as fichas.';
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> save(CharacterNote note, {required bool editing}) async {
    if (editing) {
      await _repository.update(note);
    } else {
      await _repository.create(note);
    }

    final updated =
        [..._notes.where((item) => item.characterId != note.characterId), note]
          ..sort(
            (a, b) => a.characterName.toLowerCase().compareTo(
              b.characterName.toLowerCase(),
            ),
          );
    _notes = List.unmodifiable(updated);
    if (!_disposed) notifyListeners();
  }

  Future<void> delete(int characterId) async {
    await _repository.delete(characterId);
    _notes = List.unmodifiable(
      _notes.where((note) => note.characterId != characterId),
    );
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
