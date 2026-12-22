import 'package:material_ui/material_ui.dart';

import '../app/navigation.dart';
import '../app/theme.dart';

/// Compact save/favorite toggle backed by local storage.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.hobbyId,
    this.compact = false,
  });

  final String hobbyId;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scope = HobbyHuntScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final saved = scope.favorites.contains(hobbyId);

    return Semantics(
      button: true,
      selected: saved,
      label: saved ? 'Remove from saved hobbies' : 'Save hobby',
      child: IconButton(
        tooltip: saved ? 'Remove from saved hobbies' : 'Save hobby',
        visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        onPressed: () => scope.onToggleFavorite(hobbyId),
        icon: Icon(
          saved ? Icons.favorite : Icons.favorite_border,
          color: saved ? AppTheme.coral : scheme.onSurfaceVariant,
          size: compact ? 20 : 22,
        ),
        style: IconButton.styleFrom(
          backgroundColor: saved
              ? scheme.secondaryContainer
              : scheme.surfaceContainerLowest,
          side: BorderSide(color: scheme.outline, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
