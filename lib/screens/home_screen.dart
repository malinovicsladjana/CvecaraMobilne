import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              color: AppColors.ink,
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final logoSize = math.min(constraints.maxWidth, 380.0);

                    return Image.asset(
                      'assets/images/slika_logo.jpg',
                      width: logoSize,
                      height: logoSize,
                      fit: BoxFit.contain,
                      semanticLabel: 'Bloom Florist & Gift Shop logo',
                    );
                  },
                ),
              ),
            ),
            const Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Dobrodošli u Bloom',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.ink,
                          fontFamily: 'serif',
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Cveće za trenutke koji se pamte.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.mutedInk,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
