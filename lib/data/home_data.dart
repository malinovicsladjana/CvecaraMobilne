import 'package:flutter/material.dart';
import 'package:cvecara/models/category_item.dart';
import 'package:cvecara/models/product_item.dart';

class HomeData {
  static const categories = [
    CategoryItem(name: 'Buketi', icon: Icons.local_florist_outlined),
    CategoryItem(name: 'Bidermajeri', icon: Icons.volunteer_activism_outlined),
    CategoryItem(name: 'Cvetni aranžmani', icon: Icons.spa_outlined),
    CategoryItem(name: 'Poklon aranžmani', icon: Icons.card_giftcard_outlined),
    CategoryItem(name: 'Saksijsko cveće', icon: Icons.yard_outlined),
    CategoryItem(name: 'Baloni', icon: Icons.celebration_outlined),
  ];

  static final bestSellers = [
    ProductItem(
      name: 'Pastelni buket',
      price: '3.500 RSD',
      icon: Icons.local_florist_outlined,
      category: 'Buketi',
      imagePath: 'assets/images/products/buket4.jpg',
    ),
    ProductItem(
      name: 'Bidermajer od ruža',
      price: '4.800 RSD',
      icon: Icons.volunteer_activism_outlined,
      category: 'Bidermajeri',
      imagePath: 'assets/images/products/bidermajer5.jpg',
    ),
    ProductItem(
      name: 'Aranžman u kutiji',
      price: '3.200 RSD',
      icon: Icons.spa_outlined,
      category: 'Cvetni aranžmani',
      imagePath: 'assets/images/products/cvetni4.jpg',
    ),
    ProductItem(
      name: 'Poklon aranžman',
      price: '4.200 RSD',
      icon: Icons.card_giftcard_outlined,
      category: 'Poklon aranžmani',
      imagePath: 'assets/images/products/poklon3.jpg',
    ),
    ProductItem(
      name: 'Saksijska palma',
      price: '2.900 RSD',
      icon: Icons.yard_outlined,
      category: 'Saksijsko cveće',
      imagePath: 'assets/images/products/saksija3.jpeg',
    ),
    ProductItem(
      name: 'Baloni za slavlje',
      price: '1.800 RSD',
      icon: Icons.celebration_outlined,
      category: 'Baloni',
      imagePath: 'assets/images/products/baloni.jpg',
    ),
  ];

  static final catalog = [
    ...bestSellers,
    ProductItem(
      name: 'Mešani buket',
      price: '3.900 RSD',
      icon: Icons.local_florist_outlined,
      category: 'Buketi',
      imagePath: 'assets/images/products/buket6.jpg',
    ),
    ProductItem(
      name: 'Lila buket',
      price: '5.200 RSD',
      icon: Icons.local_florist_outlined,
      category: 'Buketi',
      imagePath: 'assets/images/products/buket9.jpg',
    ),
    ProductItem(
      name: 'Bidermajer sa belim i roze ružama',
      price: '5.500 RSD',
      icon: Icons.volunteer_activism_outlined,
      category: 'Bidermajeri',
      imagePath: 'assets/images/products/bidermajer6.jpg',
    ),
    ProductItem(
      name: 'Ruže u kutiji',
      price: '4.600 RSD',
      icon: Icons.spa_outlined,
      category: 'Cvetni aranžmani',
      imagePath: 'assets/images/products/cvetni5.jpg',
    ),
    ProductItem(
      name: 'Elegantni poklon set',
      price: '3.800 RSD',
      icon: Icons.card_giftcard_outlined,
      category: 'Poklon aranžmani',
      imagePath: 'assets/images/products/poklon7.jpg',
    ),
    ProductItem(
      name: 'Saksijska biljka',
      price: '1.500 RSD',
      icon: Icons.yard_outlined,
      category: 'Saksijsko cveće',
      imagePath: 'assets/images/products/saksija8.jpeg',
    ),
    ProductItem(
      name: 'Baloni za posebne događaje',
      price: '2.100 RSD',
      icon: Icons.celebration_outlined,
      category: 'Baloni',
      imagePath: 'assets/images/products/baloni2.jpg',
    ),
  ];

  static void addProduct(ProductItem product) {
    catalog.add(product);
  }

  static void updateProduct(ProductItem original, ProductItem updated) {
    final index = catalog.indexOf(original);
    if (index != -1) {
      catalog[index] = updated;
    }

    final bestSellerIndex = bestSellers.indexOf(original);
    if (bestSellerIndex != -1) {
      bestSellers[bestSellerIndex] = updated;
    }
  }

  static void removeProduct(ProductItem product) {
    catalog.remove(product);
    bestSellers.remove(product);
  }
}
