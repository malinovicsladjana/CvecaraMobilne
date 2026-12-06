import 'package:flutter/material.dart';

class ProductItem {
  const ProductItem({
    required this.name,
    required this.price,
    required this.icon,
    this.imagePath,
  });

  final String name;
  final String price;
  final IconData icon;
  final String? imagePath;
}
