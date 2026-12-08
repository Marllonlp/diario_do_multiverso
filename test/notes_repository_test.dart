import 'dart:io';

import 'package:diario_do_multiverso/data/notes_repository.dart';
import 'package:diario_do_multiverso/models/character_note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test(
    'SQLite guarda a ficha editada após reabrir e permite excluí-la',
    () async {
      sqfliteFfiInit();
      final directory = await Directory.systemTemp.createTemp(
        'multiverso_test_',
      );
      final path = p.join(directory.path, 'test.db');
      final repository = NotesRepository(databaseFactoryFfiNoIsolate, path);
      addTearDown(() async {
        await repository.close();
        await directory.delete(recursive: true);
      });

      CharacterNote note(int rating, String text) => CharacterNote(
        characterId: 2,
        characterName: 'Morty Smith',
        imageUrl: 'https://example.com/morty.png',
        rating: rating,
        note: text,
      );

      expect(await repository.listNotes(), isEmpty);
      await repository.create(note(3, 'Primeira anotação'));
      await expectLater(
        repository.create(note(5, 'Duplicada')),
        throwsException,
      );
      expect((await repository.listNotes()).single.rating, 3);

      await repository.update(note(4, 'Anotação revisada'));
      await repository.close();

      final restored = (await repository.listNotes()).single;
      expect(restored.note, 'Anotação revisada');
      expect(restored.rating, 4);

      await repository.delete(restored.characterId);
      await repository.close();
      expect(await repository.listNotes(), isEmpty);
    },
  );
}
