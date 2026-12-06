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

  static const bestSellers = [
    ProductItem(
      name: 'Pastelni buket',
      price: '3.500 RSD',
      icon: Icons.local_florist_outlined,
      imagePath: 'assets/images/products/buket4.jpg',
    ),
    ProductItem(
      name: 'Bidermajer od ruža',
      price: '4.800 RSD',
      icon: Icons.volunteer_activism_outlined,
      imagePath: 'assets/images/products/bidermajer5.jpg',
    ),
    ProductItem(
      name: 'Aranžman u kutiji',
      price: '3.200 RSD',
      icon: Icons.spa_outlined,
      imagePath: 'assets/images/products/cvetni4.jpg',
    ),
    ProductItem(
      name: 'Poklon aranžman',
      price: '4.200 RSD',
      icon: Icons.card_giftcard_outlined,
      imagePath: 'assets/images/products/poklon3.jpg',
    ),
    ProductItem(
      name: 'Zelena biljka u saksiji',
      price: '2.900 RSD',
      icon: Icons.yard_outlined,
      imagePath: 'assets/images/products/saksija3.jpeg',
    ),
    ProductItem(
      name: 'Baloni za slavlje',
      price: '1.800 RSD',
      icon: Icons.celebration_outlined,
      imagePath: 'assets/images/products/baloni.jpg',
    ),
  ];
}
