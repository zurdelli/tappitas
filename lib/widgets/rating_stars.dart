import 'package:flutter/material.dart';
import 'package:tappitas/widgets/labels.dart';

/// Rating from 0 to 5. Can be changed when [onChanged] is given: tapping the
/// current value again removes it.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.onChanged});

  final double rating;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    Icon star(int i) => Icon(
          rating >= i
              ? Icons.star_rounded
              : (rating >= i - 0.5
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded),
          color: color,
        );

    if (onChanged == null) {
      return Semantics(
        label: '${context.l10n.rating}: $rating / 5',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [for (var i = 1; i <= 5; i++) star(i)],
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: '$i / 5',
            onPressed: () => onChanged!(rating == i ? 0 : i.toDouble()),
            icon: star(i),
          ),
      ],
    );
  }
}
