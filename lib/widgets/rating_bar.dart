import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class CustomRatingBar extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final bool interactive;
  final Function(double)? onRatingUpdate;

  const CustomRatingBar({
    super.key,
    required this.rating,
    required this.reviewCount,
    this.interactive = false,
    this.onRatingUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RatingBar.builder(
          initialRating: rating,
          minRating: 1,
          direction: Axis.horizontal,
          allowHalfRating: true,
          itemCount: 5,
          itemSize: 20,
          ignoreGestures: !interactive,
          itemBuilder: (context, _) => const Icon(
            Icons.star,
            color: Colors.amber,
          ),
          onRatingUpdate: (rating) {
            if (onRatingUpdate != null) onRatingUpdate!(rating);
          },
        ),
        const SizedBox(width: 8),
        Text(
          '($reviewCount)',
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
} 
