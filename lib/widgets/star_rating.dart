import 'package:flutter/material.dart';

/// Tappable 1–5 star row. Pass [onRated] to make it interactive;
/// omit it (or pass null) for a read-only display.
class StarRating extends StatelessWidget {
  final int value;       // 0 = none selected
  final double? display; // fractional average for read-only mode
  final ValueChanged<int>? onRated;
  final double size;

  const StarRating({
    super.key,
    this.value = 0,
    this.display,
    this.onRated,
    this.size = 32,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final starNumber = i + 1;
        final filled = display != null
            ? starNumber <= display!.round()
            : starNumber <= value;
        final icon = filled ? Icons.star : Icons.star_border;
        final star = Icon(icon, color: color, size: size);
        if (onRated == null) return star;
        return GestureDetector(
          onTap: () => onRated!(starNumber),
          child: star,
        );
      }),
    );
  }
}
