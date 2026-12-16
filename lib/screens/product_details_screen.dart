import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/cart_data.dart';
import 'package:cvecara/models/product_item.dart';
import 'package:cvecara/models/shop_order.dart';
import 'package:cvecara/screens/cart_screen.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:cvecara/screens/auth_screen.dart';
import 'package:cvecara/data/shop_data.dart';
import 'package:provider/provider.dart';
import 'package:cvecara/widgets/product_image.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final ProductItem product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int quantity = 1;

  String get description =>
      widget.product.description ??
      'Nežno aranžiran ${widget.product.category.toLowerCase()} spreman '
          'da ulepša poseban trenutak.';

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final auth = context.watch<AuthData>();
    final shop = context.watch<ShopData>();
    final reviews = shop.reviewsFor(product);
    final remainingStock = product.stock - (CartData.items[product] ?? 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalji proizvoda'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  tooltip: 'Korpa',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CartScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.shopping_bag_outlined),
                ),
                if (CartData.totalQuantity > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: const BoxDecoration(
                        color: AppColors.rose,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${CartData.totalQuantity}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                color: AppColors.beige,
                child: ProductImage(product: product, iconSize: 96),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.beige,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.category,
                      style: const TextStyle(
                        color: AppColors.mutedInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.price,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        reviews.isEmpty
                            ? 'Nema ocena'
                            : '${shop.ratingFor(product).toStringAsFixed(1)}  (${reviews.length})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Text(
                        product.isAvailable
                            ? 'Dostupno: $remainingStock'
                            : 'Nije dostupno',
                        style: TextStyle(
                          color: product.isAvailable
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Opis',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ocene kupaca',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _writeReview(context, auth.isCustomer),
                        icon: const Icon(Icons.rate_review_outlined),
                        label: const Text('Ostavi recenziju'),
                      ),
                    ],
                  ),
                  if (reviews.isEmpty)
                    const Text('Još nema recenzija za ovaj proizvod.')
                  else
                    for (final review in reviews.reversed.take(3))
                      _ReviewTile(review: review),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Text(
                        'Količina',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.beige),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: 'Smanji količinu',
                              onPressed: quantity == 1
                                  ? null
                                  : () => setState(() => quantity--),
                              icon: const Icon(Icons.remove),
                            ),
                            SizedBox(
                              width: 32,
                              child: Text(
                                '$quantity',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Povećaj količinu',
                              onPressed: quantity >= remainingStock
                                  ? null
                                  : () => setState(() => quantity++),
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: AppColors.ivory,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed:
                          !product.isAvailable ||
                              remainingStock <= 0 ||
                              quantity > remainingStock
                          ? null
                          : () async {
                              if (!auth.isAuthenticated) {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const AuthScreen(
                                      initialRegistration: true,
                                    ),
                                  ),
                                );
                                return;
                              }
                              try {
                                await CartData.add(product, quantity);
                              } on CartPersistenceException catch (error) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(error.toString())),
                                  );
                                }
                                return;
                              }
                              if (!context.mounted) return;
                              setState(() {});
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '$quantity ${quantity == 1 ? "proizvod" : "proizvoda"} dodato u korpu.',
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: const Text(
                        'Dodaj u korpu',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _writeReview(BuildContext context, bool isCustomer) async {
    if (!isCustomer) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Prijavite se kao kupac da biste ocenili proizvod.'),
        ),
      );
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const AuthScreen(initialRegistration: true),
        ),
      );
      return;
    }

    final review = await showDialog<ProductReview>(
      context: context,
      builder: (_) => _ReviewDialog(author: context.read<AuthData>().user.name),
    );
    if (review != null && context.mounted) {
      context.read<ShopData>().addReview(widget.product, review);
    }
  }
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog({required this.author});

  final String author;

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _commentController = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Recenzija proizvoda'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int>(
            initialValue: _rating,
            decoration: const InputDecoration(labelText: 'Ocena'),
            items: [
              for (var value = 5; value >= 1; value--)
                DropdownMenuItem(value: value, child: Text('$value ★')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _rating = value);
            },
          ),
          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Komentar (opciono)'),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Otkaži'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(
          context,
          ProductReview(
            author: widget.author,
            rating: _rating,
            comment: _commentController.text.trim(),
            createdAt: DateTime.now(),
          ),
        ),
        child: const Text('Objavi'),
      ),
    ],
  );
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final ProductReview review;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Row(
      children: [
        Expanded(child: Text(review.author)),
        Text(List.filled(review.rating, '★').join()),
      ],
    ),
    subtitle: review.comment.isEmpty ? null : Text(review.comment),
  );
}
