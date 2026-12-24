import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/theme/app_colors.dart';

class StarRatingBar extends StatelessWidget {
  const StarRatingBar({
    required this.rating,
    required this.onChanged,
    super.key,
    this.size = 34,
  });

  final int rating;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        final isFilled = starValue <= rating;
        return IconButton(
          onPressed: () => onChanged(starValue),
          tooltip: '$starValue star${starValue == 1 ? '' : 's'}',
          icon: Icon(
            isFilled ? Icons.star : Icons.star_border,
            color: isFilled ? AppColors.accentYellow : AppColors.borderStrong,
            size: size,
          ),
        );
      }),
    );
  }
}
