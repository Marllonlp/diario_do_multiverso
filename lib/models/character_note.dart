import 'package:characters/characters.dart';

class CharacterNote {
  CharacterNote({
    required this.characterId,
    required this.characterName,
    required this.imageUrl,
    required this.rating,
    required String note,
  }) : note = note.trim() {
    if (rating < 1 || rating > 5) {
      throw ArgumentError.value(rating, 'rating', 'Use uma nota de 1 a 5.');
    }
    if (this.note.isEmpty || this.note.characters.length > maxLength) {
      throw ArgumentError('Escreva uma anotação de até $maxLength caracteres.');
    }
  }

  factory CharacterNote.fromRow(Map<String, Object?> row) {
    return CharacterNote(
      characterId: row['character_id'] as int,
      characterName: row['character_name'] as String,
      imageUrl: row['image_url'] as String,
      rating: row['rating'] as int,
      note: row['note'] as String,
    );
  }

  static const maxLength = 500;

  final int characterId;
  final String characterName;
  final String imageUrl;
  final int rating;
  final String note;

  Map<String, Object?> toRow() => {
    'character_id': characterId,
    'character_name': characterName,
    'image_url': imageUrl,
    'rating': rating,
    'note': note,
  };
}
