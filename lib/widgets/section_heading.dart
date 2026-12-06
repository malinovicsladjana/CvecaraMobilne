import 'package:flutter/material.dart';
import 'package:cvecara/consts/app_colors.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: AppColors.ink,
        fontFamily: 'serif',
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
