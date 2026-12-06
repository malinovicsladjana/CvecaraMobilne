import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/home_data.dart';
import 'package:cvecara/widgets/category_tile.dart';
import 'package:cvecara/widgets/content_container.dart';
import 'package:cvecara/widgets/featured_banner.dart';
import 'package:cvecara/widgets/product_tile.dart';
import 'package:cvecara/widgets/section_heading.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              width: double.infinity,
              color: AppColors.ink,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: Image.asset(
                  'assets/images/slika_logo.jpg',
                  width: 140,
                  height: 140,
                  fit: BoxFit.contain,
                  semanticLabel: 'Bloom Florist & Gift Shop logo',
                ),
              ),
            ),
            ContentContainer(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dobrodošli u Bloom',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Cveće za trenutke koji se pamte.',
                      style: Theme.of(context).textTheme.bodyMedium,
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
                        itemBuilder: (context, index) =>
                            CategoryTile(category: HomeData.categories[index]),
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
