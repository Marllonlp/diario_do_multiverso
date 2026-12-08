import 'package:flutter/foundation.dart';

import '../data/character_api.dart';
import '../models/character.dart';

class CatalogViewModel extends ChangeNotifier {
  CatalogViewModel(this._api);

  final CharacterApi _api;
  List<Character> _characters = const [];
  String _query = '';
  int _page = 0;
  int _requestId = 0;
  bool _hasMore = false;
  bool _loading = false;
  String? _error;

  List<Character> get characters => _characters;
  bool get hasMore => _hasMore;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> search(String query) {
    _query = query.trim();
    _page = 0;
    _characters = const [];
    _hasMore = false;
    return _fetchNextPage();
  }

  Future<void> retry() => _fetchNextPage();

  Future<void> loadMore() async {
    if (_loading || !_hasMore) return;
    await _fetchNextPage();
  }

  Future<void> _fetchNextPage() async {
    final requestId = ++_requestId;
    final nextPage = _page + 1;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.fetchCharacters(query: _query, page: nextPage);
      if (requestId != _requestId) return;

      _characters = List.unmodifiable([..._characters, ...result.characters]);
      _page = nextPage;
      _hasMore = result.hasNextPage;
    } catch (_) {
      if (requestId != _requestId) return;
      _error = 'Não foi possível carregar os personagens.';
    } finally {
      if (requestId == _requestId) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _requestId++;
    super.dispose();
  }
}
