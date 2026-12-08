import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/character.dart';

class CharacterPage {
  const CharacterPage(this.characters, {required this.hasNextPage});

  final List<Character> characters;
  final bool hasNextPage;
}

class CharacterApi {
  CharacterApi(this._client);

  final http.Client _client;

  Future<CharacterPage> fetchCharacters({
    required String query,
    required int page,
  }) async {
    final url = Uri.https('rickandmortyapi.com', '/api/character/', {
      'page': page.toString(),
      if (query.isNotEmpty) 'name': query,
    });
    final response = await _client
        .get(url)
        .timeout(const Duration(seconds: 12));

    if (response.statusCode == 404 && query.isNotEmpty && page == 1) {
      return const CharacterPage([], hasNextPage: false);
    }
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Resposta inesperada da API (${response.statusCode}).',
        url,
      );
    }

    final json =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final results = json['results'] as List<dynamic>;
    final info = json['info'] as Map<String, dynamic>;

    return CharacterPage(
      results
          .map((item) => Character.fromJson(item as Map<String, dynamic>))
          .toList(),
      hasNextPage: info['next'] != null,
    );
  }
}
