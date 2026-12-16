import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cvecara/models/product_item.dart';
import 'package:cvecara/data/home_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartPersistenceException implements Exception {
  const CartPersistenceException(this.cause);

  final Object cause;

  @override
  String toString() => 'Greška pri čuvanju korpe: $cause';
}

class CartData {
  static const _storageKey = 'cart_items';
  static final Map<ProductItem, int> items = {};

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final storedItems = preferences.getString(_storageKey);
    if (storedItems == null) return;

    final decodedItems = jsonDecode(storedItems);
    if (decodedItems is! List) {
      throw const FormatException('Sačuvana korpa nije u ispravnom formatu.');
    }

    items.clear();
    for (final decodedItem in decodedItems) {
      if (decodedItem is! Map<String, dynamic>) {
        throw const FormatException('Stavka sačuvane korpe nije ispravna.');
      }

      final name = decodedItem['name'];
      final category = decodedItem['category'];
      final quantity = decodedItem['quantity'];
      if (name is! String || category is! String || quantity is! int) {
        throw const FormatException('Podaci sačuvane korpe nisu ispravni.');
      }

      ProductItem? product;
      for (final catalogProduct in HomeData.catalog) {
        if (catalogProduct.name == name &&
            catalogProduct.category == category) {
          product = catalogProduct;
          break;
        }
      }
      product ??= ProductItem(
        name: name,
        price: decodedItem['price'] as String,
        category: category,
        icon: _iconForCategory(category),
        imagePath: decodedItem['imagePath'] as String?,
        imageUrl: decodedItem['imageUrl'] as String?,
        description: decodedItem['description'] as String?,
        stock: decodedItem['stock'] as int,
        rating: (decodedItem['rating'] as num).toDouble(),
      );

      if (product.isAvailable && quantity > 0) {
        items[product] = quantity.clamp(1, product.stock).toInt();
      }
    }
  }

  static Future<void> add(ProductItem product, int quantity) async {
    if (!product.isAvailable) return;
    final currentQuantity = items[product] ?? 0;
    items[product] = (currentQuantity + quantity)
        .clamp(0, product.stock)
        .toInt();
    await _persist();
  }

  static int get totalQuantity =>
      items.values.fold(0, (total, quantity) => total + quantity);

  static Future<void> updateQuantity(ProductItem product, int quantity) async {
    if (quantity <= 0 || !product.isAvailable) {
      items.remove(product);
    } else {
      items[product] = quantity.clamp(0, product.stock).toInt();
    }
    await _persist();
  }

  static Future<void> replaceProduct(
    ProductItem original,
    ProductItem updated,
  ) async {
    final quantity = items.remove(original);
    if (quantity != null && updated.isAvailable) {
      items[updated] = quantity.clamp(0, updated.stock).toInt();
      if (items[updated] == 0) items.remove(updated);
    }
    await _persist();
  }

  static Future<void> remove(ProductItem product) async {
    items.remove(product);
    await _persist();
  }

  static Future<void> clear() async {
    items.clear();
    await _persist();
  }

  static int get totalPrice {
    return items.entries.fold(0, (total, entry) {
      final digits = entry.key.price.replaceAll(RegExp(r'[^\d]'), '');
      final price = int.tryParse(digits) ?? 0;
      return total + price * entry.value;
    });
  }

  static Future<void> _persist() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final stored = await preferences.setString(
        _storageKey,
        jsonEncode([
          for (final entry in items.entries)
            {
              'name': entry.key.name,
              'price': entry.key.price,
              'category': entry.key.category,
              'imagePath': entry.key.imagePath,
              'imageUrl': entry.key.imageUrl,
              'description': entry.key.description,
              'stock': entry.key.stock,
              'rating': entry.key.rating,
              'quantity': entry.value,
            },
        ]),
      );
      if (!stored) {
        throw const CartPersistenceException('Čuvanje korpe nije potvrđeno.');
      }
    } on CartPersistenceException {
      rethrow;
    } on Exception catch (error) {
      throw CartPersistenceException(error);
    }
  }

  static IconData _iconForCategory(String category) {
    for (final item in HomeData.categories) {
      if (item.name == category) return item.icon;
    }
    return Icons.local_florist_outlined;
  }
}
