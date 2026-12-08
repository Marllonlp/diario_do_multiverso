import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../view_models/catalog_view_model.dart';
import '../view_models/notes_view_model.dart';
import 'note_editor.dart';
import 'widgets/character_avatar.dart';
import 'widgets/list_message.dart';

class CatalogTab extends StatefulWidget {
  const CatalogTab({super.key});

  @override
  State<CatalogTab> createState() => _CatalogTabState();
}

class _CatalogTabState extends State<CatalogTab> {
  final _search = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _submitSearch() {
    FocusScope.of(context).unfocus();
    if (_scroll.hasClients) _scroll.jumpTo(0);
    context.read<CatalogViewModel>().search(_search.text);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogViewModel>();
    final notes = context.watch<NotesViewModel>();

    Widget results;
    if (catalog.characters.isEmpty) {
      if (catalog.loading) {
        results = const Center(child: CircularProgressIndicator());
      } else if (catalog.error case final message?) {
        results = ListMessage(
          icon: Icons.cloud_off_outlined,
          message: message,
          onRetry: catalog.retry,
        );
      } else {
        results = const ListMessage(
          icon: Icons.search_off_outlined,
          message: 'Nenhum personagem encontrado. Tente outro nome.',
        );
      }
    } else {
      final showFooter =
          catalog.hasMore || catalog.loading || catalog.error != null;
      results = ListView.builder(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        itemCount: catalog.characters.length + (showFooter ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == catalog.characters.length) {
            if (catalog.loading) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (catalog.error case final message?) {
              return ListMessage(
                icon: Icons.cloud_off_outlined,
                message: message,
                onRetry: catalog.retry,
              );
            }
            return Center(
              child: OutlinedButton(
                onPressed: catalog.loadMore,
                child: const Text('Carregar mais'),
              ),
            );
          }

          final character = catalog.characters[index];
          final existing = notes.noteFor(character.id);
          final canOpen = !notes.loading && notes.error == null;
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              leading: CharacterAvatar(character.imageUrl),
              title: Text(character.name),
              subtitle: Text('${character.species} · ${character.origin}'),
              trailing: Icon(
                existing == null ? Icons.note_add_outlined : Icons.edit_note,
                semanticLabel: existing == null
                    ? 'Criar ficha'
                    : 'Editar ficha',
              ),
              enabled: canOpen,
              onTap: !canOpen
                  ? null
                  : () {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => NoteEditor(
                            characterId: character.id,
                            characterName: character.name,
                            imageUrl: character.imageUrl,
                            existingNote: existing,
                          ),
                        ),
                      );
                    },
            ),
          );
        },
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _submitSearch(),
            decoration: InputDecoration(
              labelText: 'Buscar personagem pelo nome',
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Limpar busca',
                    onPressed: () {
                      _search.clear();
                      _submitSearch();
                    },
                    icon: const Icon(Icons.clear),
                  ),
                  IconButton(
                    tooltip: 'Buscar',
                    onPressed: _submitSearch,
                    icon: const Icon(Icons.search),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (notes.error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: OutlinedButton.icon(
              onPressed: notes.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar acessar as fichas novamente'),
            ),
          ),
        Expanded(child: results),
      ],
    );
  }
}
