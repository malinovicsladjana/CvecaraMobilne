import 'package:flutter/material.dart';

class ProductItem {
  const ProductItem({
    required this.name,
    required this.price,
    required this.icon,
    required this.category,
    this.imagePath,
    this.imageUrl,
    this.description,
    this.stock = 10,
    this.rating = 0,
  });

  final String name;
  final String price;
  final IconData icon;
  final String category;
  final String? imagePath;
  final String? imageUrl;
  final String? description;
  final int stock;
  final double rating;

  bool get isAvailable => stock > 0;
}
