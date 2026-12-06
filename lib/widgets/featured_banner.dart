import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';

class FeaturedBanner extends StatelessWidget {
  const FeaturedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.beige,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BIRANI SA LJUBAVLJU',
                  style: TextStyle(
                    color: AppColors.mutedInk,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Ulepšaj nečiji dan.',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontFamily: 'serif',
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Pronađi buket za svaki povod.',
                  style: TextStyle(color: AppColors.mutedInk, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.local_florist_outlined,
            size: math.min(72, MediaQuery.sizeOf(context).width * 0.18),
            color: AppColors.rose,
          ),
        ],
      ),
    );
  }
}
