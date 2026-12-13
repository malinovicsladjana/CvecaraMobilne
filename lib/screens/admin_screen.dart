import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/home_data.dart';
import 'package:cvecara/models/product_item.dart';
import 'package:flutter/material.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administracija'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppColors.rose,
          tabs: const [
            Tab(text: 'Proizvodi'),
            Tab(text: 'Korisnici'),
            Tab(text: 'Porudžbine'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _ProductsAdmin(onChanged: () => setState(() {})),
          const _UsersAdmin(),
          const _OrdersAdmin(),
        ],
      ),
    );
  }
}

class _ProductsAdmin extends StatelessWidget {
  const _ProductsAdmin({required this.onChanged});

  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: () => _showProductDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('Dodaj proizvod'),
        ),
        const SizedBox(height: 12),
        for (final product in HomeData.catalog)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: Colors.white,
            child: ListTile(
              leading: Icon(product.icon, color: AppColors.rose),
              title: Text(product.name),
              subtitle: Text('${product.category} · ${product.price}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Izmeni cenu',
                    onPressed: () =>
                        _showProductDialog(context, product: product),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Obriši proizvod',
                    onPressed: () {
                      HomeData.removeProduct(product);
                      onChanged();
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _showProductDialog(BuildContext context, {ProductItem? product}) {
    final nameController = TextEditingController(text: product?.name);
    final priceController = TextEditingController(text: product?.price);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(product == null ? 'Novi proizvod' : 'Izmena proizvoda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Naziv'),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Cena'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Otkaži'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              final price = priceController.text.trim();
              if (name.isEmpty || price.isEmpty) return;
              if (product == null) {
                HomeData.addProduct(
                  ProductItem(
                    name: name,
                    price: price,
                    icon: Icons.local_florist_outlined,
                    category: 'Buketi',
                  ),
                );
              } else {
                HomeData.updateProduct(
                  product,
                  ProductItem(
                    name: name,
                    price: price,
                    icon: product.icon,
                    category: product.category,
                    imagePath: product.imagePath,
                    description: product.description,
                  ),
                );
              }
              onChanged();
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Sačuvaj'),
          ),
        ],
      ),
    );
  }
}

class _UsersAdmin extends StatelessWidget {
  const _UsersAdmin();

  @override
  Widget build(BuildContext context) {
    const users = [
      ('Demo kupac', 'kupac@bloom.rs', 'Kupac'),
      ('Mila Jovanović', 'mila@bloom.rs', 'Kupac'),
      ('Sadržaj admin', 'admin@bloom.rs', 'Administrator'),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final user in users)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: Colors.white,
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(user.$1),
              subtitle: Text('${user.$2} · ${user.$3}'),
            ),
          ),
      ],
    );
  }
}

class _OrdersAdmin extends StatelessWidget {
  const _OrdersAdmin();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          color: Colors.white,
          child: ListTile(
            title: Text('#1001 · Bidermajer od ruža'),
            subtitle: Text('Plaćeno · Isporučeno'),
            trailing: Icon(Icons.local_shipping_outlined),
          ),
        ),
        Card(
          color: Colors.white,
          child: ListTile(
            title: Text('#1002 · Pastelni buket'),
            subtitle: Text('Plaćanje pouzećem · U pripremi'),
            trailing: Icon(Icons.schedule_outlined),
          ),
        ),
      ],
    );
  }
}
