import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:cvecara/data/shop_data.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<ShopData>().ordersFor(
      context.watch<AuthData>().user.email,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Moje porudžbine')),
      body: orders.isEmpty
          ? const Center(child: Text('Još nemate porudžbina.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                final inProgress = order.status != 'Isporučeno';
                return Card(
                  margin: EdgeInsets.zero,
                  color: Theme.of(context).cardColor,
                  child: ListTile(
                    title: Text(
                      '#${order.id} · ${order.productSummary}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${order.total} RSD · ${order.paymentMethod}\n'
                      '${order.createdAt.day}.${order.createdAt.month}.${order.createdAt.year}.',
                    ),
                    isThreeLine: true,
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
                        order.status,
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
