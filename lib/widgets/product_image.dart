import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/models/product_item.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.fit = BoxFit.cover,
    this.iconSize = 48,
  });

  final ProductItem product;
  final BoxFit fit;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.imageUrl?.trim();
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }

    final imagePath = product.imagePath;
    if (imagePath != null) {
      return Image.asset(
        imagePath,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() =>
      Icon(product.icon, color: AppColors.rose, size: iconSize);
}
