import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Displays a product image from a network URL or local asset,
/// falling back to a food icon placeholder when empty or on error.
class ProductImage extends StatelessWidget {
  final String imageUrl;
  final double placeholderIconSize;

  const ProductImage({
    super.key,
    required this.imageUrl,
    this.placeholderIconSize = 52,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = imageUrl.trim();
    if (trimmed.isEmpty) {
      return _Placeholder(iconSize: placeholderIconSize);
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: AppColors.primaryLight,
            alignment: Alignment.center,
            child: const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) =>
            _Placeholder(iconSize: placeholderIconSize),
      );
    }

    return Image.asset(
      trimmed,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) =>
          _Placeholder(iconSize: placeholderIconSize),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final double iconSize;

  const _Placeholder({required this.iconSize});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.primaryLight,
      child: Icon(
        Icons.fastfood_rounded,
        size: iconSize,
        color: AppColors.primary.withAlpha(120),
      ),
    );
  }
}
