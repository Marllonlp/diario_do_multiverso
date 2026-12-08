import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/character_note.dart';
import '../view_models/notes_view_model.dart';
import 'widgets/character_avatar.dart';

class NoteEditor extends StatefulWidget {
  const NoteEditor({
    super.key,
    required this.characterId,
    required this.characterName,
    required this.imageUrl,
    this.existingNote,
  });

  final int characterId;
  final String characterName;
  final String imageUrl;
  final CharacterNote? existingNote;

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  final _form = GlobalKey<FormState>();
  late final _note = TextEditingController(text: widget.existingNote?.note);
  late int? _rating = widget.existingNote?.rating;
  bool _busy = false;

  bool get _editing => widget.existingNote != null;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;

    final note = CharacterNote(
      characterId: widget.characterId,
      characterName: widget.characterName,
      imageUrl: widget.imageUrl,
      rating: _rating!,
      note: _note.text,
    );
    await _perform(
      () => context.read<NotesViewModel>().save(note, editing: _editing),
      _editing ? 'Ficha atualizada.' : 'Ficha criada.',
      'Não foi possível salvar a ficha. Tente novamente.',
    );
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir ficha?'),
        content: Text(
          'A anotação sobre ${widget.characterName} será removida.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true || _busy) return;

    await _perform(
      () => context.read<NotesViewModel>().delete(widget.characterId),
      'Ficha excluída.',
      'Não foi possível excluir a ficha. Tente novamente.',
    );
  }

  Future<void> _perform(
    Future<void> Function() operation,
    String successMessage,
    String errorMessage,
  ) async {
    setState(() => _busy = true);
    try {
      await operation();
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
      return;
    }

    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(content: Text(successMessage)));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editing ? 'Editar ficha' : 'Nova ficha'),
          actions: [
            if (_editing)
              IconButton(
                tooltip: 'Excluir ficha',
                onPressed: _busy ? null : _delete,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Row(
                      children: [
                        CharacterAvatar(widget.imageUrl, size: 72),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            widget.characterName,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<int>(
                      initialValue: _rating,
                      decoration: const InputDecoration(labelText: 'Nota'),
                      items: [
                        for (var rating = 1; rating <= 5; rating++)
                          DropdownMenuItem(
                            value: rating,
                            child: Text('$rating de 5'),
                          ),
                      ],
                      onChanged: _busy ? null : (rating) => _rating = rating,
                      validator: (rating) =>
                          rating == null ? 'Selecione uma nota.' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _note,
                      enabled: !_busy,
                      maxLength: CharacterNote.maxLength,
                      minLines: 4,
                      maxLines: 7,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Anotação',
                        alignLabelWithHint: true,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Escreva uma anotação.';
                        }
                        if (value.trim().characters.length >
                            CharacterNote.maxLength) {
                          return 'Use até ${CharacterNote.maxLength} caracteres.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _busy ? null : _save,
                      child: Text(_busy ? 'Aguarde…' : 'Salvar ficha'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
