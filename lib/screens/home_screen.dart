import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/home_data.dart';
import 'package:cvecara/widgets/category_tile.dart';
import 'package:cvecara/widgets/content_container.dart';
import 'package:cvecara/widgets/featured_banner.dart';
import 'package:cvecara/widgets/product_tile.dart';
import 'package:cvecara/widgets/section_heading.dart';
import 'package:cvecara/screens/catalog_screen.dart';
import 'package:cvecara/screens/cart_screen.dart';
import 'package:cvecara/data/cart_data.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:cvecara/data/shop_data.dart';
import 'package:cvecara/screens/account_screen.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<ShopData>();
    final auth = context.watch<AuthData>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              width: double.infinity,
              color: AppColors.ink,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    'assets/images/slika_logo.jpg',
                    width: 140,
                    height: 140,
                    fit: BoxFit.contain,
                    semanticLabel: 'Bloom Florist & Gift Shop logo',
                  ),
                  Positioned(
                    right: 12,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CatalogScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.search),
                          color: AppColors.ivory,
                          tooltip: 'Pretraži proizvode',
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AccountScreen(),
                              ),
                            );
                          },
                          icon: Icon(
                            auth.isAuthenticated
                                ? Icons.person
                                : Icons.person_outline,
                          ),
                          color: AppColors.ivory,
                          tooltip: auth.isAuthenticated
                              ? 'Moj nalog'
                              : 'Prijava i registracija',
                        ),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            IconButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const CartScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.shopping_bag_outlined),
                              color: AppColors.ivory,
                              tooltip: 'Korpa',
                            ),
                            if (CartData.totalQuantity > 0)
                              Positioned(
                                right: 4,
                                top: 0,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 18,
                                    minHeight: 18,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ContentContainer(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dobrodošli u Bloom',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Cveće za trenutke koji se pamte.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CatalogScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.grid_view_outlined),
                          label: const Text('Katalog'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const FeaturedBanner(),
                    const SizedBox(height: 28),
                    const SectionHeading(title: 'Kategorije'),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 116,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: HomeData.categories.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final category = HomeData.categories[index];
                          return CategoryTile(
                            category: category,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => CatalogScreen(
                                    initialCategory: category.name,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 28),
                    const SectionHeading(title: 'Najprodavaniji proizvodi'),
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columnCount = constraints.maxWidth >= 540 ? 3 : 2;

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: HomeData.bestSellers.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columnCount,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.76,
                              ),
                          itemBuilder: (context, index) =>
                              ProductTile(product: HomeData.bestSellers[index]),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
