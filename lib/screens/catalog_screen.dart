import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/home_data.dart';
import 'package:cvecara/data/shop_data.dart';
import 'package:cvecara/data/cart_data.dart';
import 'package:cvecara/models/product_item.dart';
import 'package:cvecara/screens/cart_screen.dart';
import 'package:cvecara/widgets/product_tile.dart';
import 'package:provider/provider.dart';

enum _CatalogSort { recommended, priceAscending, priceDescending }

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.initialCategory = 'Sve'});

  final String initialCategory;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late String selectedCategory;
  _CatalogSort selectedSort = _CatalogSort.recommended;
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<ProductItem> get filteredProducts {
    final query = searchController.text.trim().toLowerCase();

    final products = HomeData.catalog.where((product) {
      final matchesCategory =
          selectedCategory == 'Sve' || product.category == selectedCategory;
      final matchesQuery =
          query.isEmpty || product.name.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    if (selectedSort != _CatalogSort.recommended) {
      products.sort((first, second) {
        final firstPrice = _priceValue(first.price);
        final secondPrice = _priceValue(second.price);
        return selectedSort == _CatalogSort.priceAscending
            ? firstPrice.compareTo(secondPrice)
            : secondPrice.compareTo(firstPrice);
      });
    }
    return products;
  }

  int _priceValue(String price) =>
      int.tryParse(price.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;

  @override
  Widget build(BuildContext context) {
    context.watch<ShopData>();
    final categories = [
      'Sve',
      ...HomeData.categories.map((category) => category.name),
    ];
    final products = filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog proizvoda'),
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
                        style: const TextStyle(
                          color: AppColors.ink,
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Pretraži cveće i poklone',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Obriši pretragu',
                          onPressed: () {
                            searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.beige),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.beige),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final selected = category == selectedCategory;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    selectedColor: AppColors.rose,
                    labelStyle: TextStyle(
                      color: selected
                          ? Theme.of(context).colorScheme.onSurface
                          : Theme.of(context).textTheme.bodyMedium?.color,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16, top: 4, bottom: 4),
              child: Align(
                alignment: Alignment.centerRight,
                child: PopupMenuButton<_CatalogSort>(
                  tooltip: 'Sortiraj proizvode',
                  initialValue: selectedSort,
                  onSelected: (sort) => setState(() => selectedSort = sort),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _CatalogSort.recommended,
                      child: Text('Preporučeno'),
                    ),
                    PopupMenuItem(
                      value: _CatalogSort.priceAscending,
                      child: Text('Cena: najniža prva'),
                    ),
                    PopupMenuItem(
                      value: _CatalogSort.priceDescending,
                      child: Text('Cena: najviša prva'),
                    ),
                  ],
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort),
                      const SizedBox(width: 6),
                      Text(switch (selectedSort) {
                        _CatalogSort.recommended => 'Sortiraj',
                        _CatalogSort.priceAscending => 'Cena ↑',
                        _CatalogSort.priceDescending => 'Cena ↓',
                      }),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: products.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Nema proizvoda koji odgovaraju pretrazi.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: products.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: MediaQuery.sizeOf(context).width >= 540
                            ? 3
                            : 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.76,
                      ),
                      itemBuilder: (context, index) =>
                          ProductTile(product: products[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
