import 'package:cvecara/consts/app_colors.dart';
import 'package:flutter/material.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const orders = [
      ('#1001', 'Bidermajer od ruža', 'Isporučeno', '4.800 RSD'),
      ('#1002', 'Pastelni buket', 'U pripremi', '3.500 RSD'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Moje porudžbine')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = orders[index];
          final inProgress = order.$3 == 'U pripremi';
          return Card(
            margin: EdgeInsets.zero,
            color: Colors.white,
            child: ListTile(
              title: Text(
                '${order.$1} · ${order.$2}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(order.$4),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: inProgress ? AppColors.rose : AppColors.beige,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.$3,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
