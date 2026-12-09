import 'package:flutter/material.dart';

class ProductItem {
  const ProductItem({
    required this.name,
    required this.price,
    required this.icon,
    required this.category,
    this.imagePath,
    this.description,
  });

  final String name;
  final String price;
  final IconData icon;
  final String category;
  final String? imagePath;
  final String? description;
}
