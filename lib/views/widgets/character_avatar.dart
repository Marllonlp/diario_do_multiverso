import 'package:material_ui/material_ui.dart';

class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar(this.imageUrl, {super.key, this.size = 56});

  final String imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: SizedBox.square(
            dimension: size,
            child: const Icon(Icons.person_outline),
          ),
        ),
      ),
    );
  }
}
