import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/api_constants.dart';

/// Cover art with a placeholder for books that have no cover, which is common
/// in the Open Library catalogue.
class BookCover extends StatelessWidget {
  const BookCover({
    required this.coverId,
    this.width = 64,
    this.height = 96,
    this.borderRadius = 10,
    super.key,
  });

  final int? coverId;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.menu_book_outlined,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: coverId == null
            ? placeholder
            : CachedNetworkImage(
                imageUrl: ApiConstants.coverUrl(coverId!),
                fit: BoxFit.cover,
                placeholder: (context, url) => placeholder,
                errorWidget: (context, url, error) => placeholder,
              ),
      ),
    );
  }
}
