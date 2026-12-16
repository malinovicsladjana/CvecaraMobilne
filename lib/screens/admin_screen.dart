import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:cvecara/data/cart_data.dart';
import 'package:cvecara/data/home_data.dart';
import 'package:cvecara/data/shop_data.dart';
import 'package:cvecara/models/product_item.dart';
import 'package:cvecara/models/shop_order.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
  Widget build(BuildContext context) => Scaffold(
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
      children: const [_ProductsAdmin(), _UsersAdmin(), _OrdersAdmin()],
    ),
  );
}

class _ProductsAdmin extends StatelessWidget {
  const _ProductsAdmin();

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopData>();
    final products = HomeData.catalog;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: () => _showProductDialog(context, shop),
          icon: const Icon(Icons.add),
          label: const Text('Dodaj proizvod'),
        ),
        const SizedBox(height: 12),
        for (final product in products)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(product.icon, color: AppColors.rose),
              title: Text(product.name),
              subtitle: Text(
                '${product.category} · ${product.price} · Zaliha: ${product.stock}',
              ),
              isThreeLine: true,
              trailing: Wrap(
                spacing: 0,
                children: [
                  IconButton(
                    tooltip: 'Izmeni proizvod',
                    onPressed: () =>
                        _showProductDialog(context, shop, product: product),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Obriši proizvod',
                    onPressed: () => _confirmDelete(context, shop, product),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ShopData shop,
    ProductItem product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Obrisati proizvod?'),
        content: Text('Proizvod „${product.name}“ biće uklonjen iz kataloga.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Otkaži'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Obriši'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await shop.removeProduct(product);
      } on CartPersistenceException catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    }
  }

  void _showProductDialog(
    BuildContext context,
    ShopData shop, {
    ProductItem? product,
  }) {
    showDialog<void>(
      context: context,
      builder: (_) => _ProductEditorDialog(product: product, shop: shop),
    );
  }
}

class _ProductEditorDialog extends StatefulWidget {
  const _ProductEditorDialog({required this.product, required this.shop});

  final ProductItem? product;
  final ShopData shop;

  @override
  State<_ProductEditorDialog> createState() => _ProductEditorDialogState();
}

class _ProductEditorDialogState extends State<_ProductEditorDialog> {
  late final _nameController = TextEditingController(
    text: widget.product?.name,
  );
  late final _priceController = TextEditingController(
    text: widget.product?.price,
  );
  late final _stockController = TextEditingController(
    text: '${widget.product?.stock ?? 0}',
  );
  late final _imageUrlController = TextEditingController(
    text: widget.product?.imageUrl,
  );
  late final _descriptionController = TextEditingController(
    text: widget.product?.description,
  );
  final _formKey = GlobalKey<FormState>();
  late final _categories = HomeData.categories
      .map((category) => category.name)
      .toList(growable: false);
  late String _selectedCategory = widget.product?.category ?? _categories.first;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.product == null ? 'Novi proizvod' : 'Izmena proizvoda'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Naziv'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Unesite naziv.'
                  : null,
            ),
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Cena (RSD)'),
              validator: (value) =>
                  value == null ||
                      !RegExp(r'\d').hasMatch(value) ||
                      (int.tryParse(value.replaceAll(RegExp(r'[^\d]'), '')) ??
                              0) <=
                          0
                  ? 'Unesite cenu veću od nule.'
                  : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Kategorija'),
              items: [
                for (final category in _categories)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            TextFormField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Zaliha'),
              validator: (value) =>
                  int.tryParse(value ?? '') == null || int.parse(value!) < 0
                  ? 'Unesite zalihu 0 ili veću.'
                  : null,
            ),
            TextFormField(
              controller: _imageUrlController,
              keyboardType: TextInputType.url,
              textCapitalization: TextCapitalization.none,
              decoration: const InputDecoration(
                labelText: 'URL slike (opciono)',
                hintText: 'https://primer.rs/slika.jpg',
                helperText: 'Unesi direktan link do javno dostupne slike.',
                prefixIcon: Icon(Icons.link),
              ),
              validator: (value) {
                final url = value?.trim() ?? '';
                if (url.isEmpty) return null;
                final uri = Uri.tryParse(url);
                if (uri == null ||
                    !uri.hasAuthority ||
                    uri.host.isEmpty ||
                    (uri.scheme != 'http' && uri.scheme != 'https')) {
                  return 'Unesi ispravan http ili https URL.';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Opis'),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Otkaži'),
      ),
      FilledButton(onPressed: _save, child: const Text('Sačuvaj')),
    ],
  );

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final priceDigits = _priceController.text.replaceAll(RegExp(r'[^\d]'), '');
    final product = ProductItem(
      name: _nameController.text.trim(),
      price: '$priceDigits RSD',
      icon: widget.product?.icon ?? Icons.local_florist_outlined,
      category: _selectedCategory,
      imagePath: widget.product?.imagePath,
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
      description: _descriptionController.text.trim(),
      stock: int.parse(_stockController.text),
      rating: widget.product?.rating ?? 0,
    );
    final original = widget.product;
    if (original == null) {
      widget.shop.addProduct(product);
    } else {
      try {
        await widget.shop.updateProduct(original, product);
      } on CartPersistenceException catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.toString())));
        }
        return;
      }
    }
    if (!mounted) return;
    Navigator.pop(context);
  }
}

class _UsersAdmin extends StatelessWidget {
  const _UsersAdmin();

  @override
  Widget build(BuildContext context) {
    final users = context.watch<AuthData>().customers;
    return users.isEmpty
        ? const Center(child: Text('Nema registrovanih kupaca.'))
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final user in users)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(user.name),
                    subtitle: Text('${user.email} · Kupac'),
                    trailing: IconButton(
                      tooltip: 'Ukloni korisnika',
                      icon: const Icon(Icons.person_remove_outlined),
                      onPressed: () => _confirmRemoveUser(context, user.email),
                    ),
                  ),
                ),
            ],
          );
  }

  Future<void> _confirmRemoveUser(BuildContext context, String email) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ukloniti korisnika?'),
        content: Text('Nalog $email biće uklonjen sa ovog uređaja.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Otkaži'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ukloni'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      try {
        await context.read<AuthData>().removeCustomer(email);
      } on AuthPersistenceException catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    }
  }
}

class _OrdersAdmin extends StatelessWidget {
  const _OrdersAdmin();

  static const statuses = [
    'Primljena',
    'U pripremi',
    'Poslata',
    'Isporučeno',
    'Otkazana',
  ];

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<ShopData>().orders.reversed.toList();
    return orders.isEmpty
        ? const Center(child: Text('Još nema porudžbina.'))
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [for (final order in orders) _orderCard(context, order)],
          );
  }

  Widget _orderCard(BuildContext context, ShopOrder order) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '#${order.id} · ${order.customerName}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(order.email),
          Text('Telefon: ${order.phone}'),
          Text(order.productSummary),
          Text('${order.total} RSD · ${order.paymentMethod}'),
          Text('Dostava: ${order.deliveryAddress}'),
          if (order.deliveryNote.isNotEmpty)
            Text('Napomena: ${order.deliveryNote}'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: order.status,
            decoration: const InputDecoration(labelText: 'Status isporuke'),
            items: [
              for (final status in statuses)
                DropdownMenuItem(value: status, child: Text(status)),
            ],
            onChanged: (status) {
              if (status != null) {
                context.read<ShopData>().updateOrderStatus(order, status);
              }
            },
          ),
        ],
      ),
    ),
  );
}
