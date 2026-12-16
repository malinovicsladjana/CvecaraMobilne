import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/cart_data.dart';
import 'package:cvecara/models/product_item.dart';
import 'package:cvecara/screens/delivery_screen.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:cvecara/screens/auth_screen.dart';
import 'package:cvecara/widgets/product_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Future<void> _updateQuantity(ProductItem product, int quantity) async {
    try {
      await CartData.updateQuantity(product, quantity);
    } on CartPersistenceException catch (error) {
      _showPersistenceError(error);
    } finally {
      if (mounted) setState(() {});
    }
  }

  Future<void> _removeProduct(ProductItem product) async {
    try {
      await CartData.remove(product);
    } on CartPersistenceException catch (error) {
      _showPersistenceError(error);
    } finally {
      if (mounted) setState(() {});
    }
  }

  Future<void> _clearCart() async {
    try {
      await CartData.clear();
    } on CartPersistenceException catch (error) {
      _showPersistenceError(error);
    } finally {
      if (mounted) setState(() {});
    }
  }

  void _showPersistenceError(CartPersistenceException error) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error.toString())));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthData>();
    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Korpa')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 64,
                  color: AppColors.mutedInk,
                ),
                const SizedBox(height: 16),
                Text(
                  'Korpu mogu koristiti samo prijavljeni kupci',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AuthScreen(),
                      ),
                    );
                  },
                  child: const Text('Prijavi se'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final entries = CartData.items.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Korpa'),
        actions: [
          if (entries.isNotEmpty)
            TextButton(
              onPressed: _clearCart,
              child: const Text(
                'Isprazni',
                style: TextStyle(color: AppColors.ivory),
              ),
            ),
        ],
      ),
      body: entries.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      size: 64,
                      color: AppColors.mutedInk,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Korpa je prazna',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final product = entry.key;
                      final quantity = entry.value;

                      return Card(
                        color: Theme.of(context).cardColor,
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: AppColors.beige,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ProductImage(
                                  product: product,
                                  iconSize: 32,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      product.price,
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'Smanji količinu',
                                        onPressed: quantity == 1
                                            ? null
                                            : () => _updateQuantity(
                                                product,
                                                quantity - 1,
                                              ),
                                        icon: const Icon(Icons.remove),
                                      ),
                                      Text(
                                        '$quantity',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Povećaj količinu',
                                        onPressed: quantity >= product.stock
                                            ? null
                                            : () => _updateQuantity(
                                                product,
                                                quantity + 1,
                                              ),
                                        icon: const Icon(Icons.add),
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    tooltip: 'Ukloni proizvod',
                                    onPressed: () => _removeProduct(product),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppColors.mutedInk,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  color: Theme.of(context).cardColor,
                  child: SafeArea(
                    top: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Ukupno',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${CartData.totalPrice} RSD',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.ink,
                            foregroundColor: AppColors.ivory,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const DeliveryScreen(),
                              ),
                            );
                          },
                          child: const Text('Nastavi do dostave'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
