import 'package:flutter/material.dart';

class StarRatingWidget extends StatelessWidget {
  final double rating;
  final double size;
  final Color color;
  final Function(double)? onRatingChanged;

  const StarRatingWidget({
    super.key,
    required this.rating,
    this.size = 20,
    this.color = Colors.amber,
    this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starIndex = index + 1.0;
        Widget icon;
        
        if (index < rating.floor()) {
          icon = Icon(
            Icons.star,
            size: size,
            color: color,
          );
        } else if (index < rating) {
          icon = Icon(
            Icons.star_half,
            size: size,
            color: color,
          );
        } else {
          icon = Icon(
            Icons.star_border,
            size: size,
            color: color,
          );
        }

        return onRatingChanged != null
            ? GestureDetector(
                onTap: () => onRatingChanged!(starIndex),
                child: icon,
              )
            : icon;
      }),
    );
  }
}

