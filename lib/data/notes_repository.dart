import 'package:sqflite_common/sqlite_api.dart';

import '../models/character_note.dart';

class NotesRepository {
  NotesRepository(this._factory, this._path);

  final DatabaseFactory _factory;
  final String _path;
  Future<Database>? _database;

  Future<Database> _open() async {
    final opening = _database ??= _factory.openDatabase(
      _path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, _) async {
          await database.execute('''
            CREATE TABLE character_notes (
              character_id INTEGER PRIMARY KEY,
              character_name TEXT NOT NULL,
              image_url TEXT NOT NULL,
              rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
              note TEXT NOT NULL CHECK (length(trim(note)) > 0)
            )
          ''');
        },
      ),
    );

    try {
      return await opening;
    } catch (_) {
      if (identical(_database, opening)) _database = null;
      rethrow;
    }
  }

  Future<List<CharacterNote>> listNotes() async {
    final database = await _open();
    final rows = await database.query(
      'character_notes',
      orderBy: 'character_name COLLATE NOCASE, character_id',
    );
    return rows.map(CharacterNote.fromRow).toList();
  }

  Future<void> create(CharacterNote note) async {
    final database = await _open();
    await database.insert('character_notes', note.toRow());
  }

  Future<void> update(CharacterNote note) async {
    final database = await _open();
    final changed = await database.update(
      'character_notes',
      {'rating': note.rating, 'note': note.note},
      where: 'character_id = ?',
      whereArgs: [note.characterId],
    );
    if (changed != 1) throw StateError('Ficha não encontrada.');
  }

  Future<void> delete(int characterId) async {
    final database = await _open();
    await database.delete(
      'character_notes',
      where: 'character_id = ?',
      whereArgs: [characterId],
    );
  }

  Future<void> close() async {
    final opening = _database;
    _database = null;
    if (opening != null) await (await opening).close();
  }
}
