import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../view_models/notes_view_model.dart';
import 'note_editor.dart';
import 'widgets/character_avatar.dart';
import 'widgets/list_message.dart';

class NotesTab extends StatelessWidget {
  const NotesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotesViewModel>();
    if (viewModel.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (viewModel.error case final message?) {
      return ListMessage(
        icon: Icons.error_outline,
        message: message,
        onRetry: viewModel.load,
      );
    }
    if (viewModel.notes.isEmpty) {
      return const ListMessage(
        icon: Icons.bookmark_border,
        message: 'Nenhuma ficha salva. Escolha um personagem em Explorar.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      itemCount: viewModel.notes.length,
      itemBuilder: (context, index) {
        final note = viewModel.notes[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            leading: CharacterAvatar(note.imageUrl),
            title: Text(note.characterName),
            subtitle: Text(
              note.note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              '${note.rating}/5',
              semanticsLabel: 'Nota ${note.rating} de 5',
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => NoteEditor(
                  characterId: note.characterId,
                  characterName: note.characterName,
                  imageUrl: note.imageUrl,
                  existingNote: note,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
