import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/cart_data.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:cvecara/data/shop_data.dart';
import 'package:cvecara/models/shop_order.dart';
import 'package:cvecara/screens/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _noteController = TextEditingController();
  String _paymentMethod = 'Plaćanje pouzećem';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final user = context.read<AuthData>().user;
    ShopOrder? order;
    try {
      order = await context.read<ShopData>().placeOrder(
        customerName: _nameController.text.trim(),
        email: user.email,
        phone: _phoneController.text.trim(),
        paymentMethod: _paymentMethod,
        deliveryAddress:
            '${_addressController.text.trim()}, ${_cityController.text.trim()}',
        deliveryNote: _noteController.text.trim(),
      );
    } on CartPersistenceException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
      return;
    }
    if (!mounted) return;
    final completedOrder = order;
    if (completedOrder == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Korpa je prazna.')));
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Porudžbina evidentirana'),
        content: Text(
          'Porudžbina #${completedOrder.id} za ${_nameController.text.trim()} '
          'je evidentirana. Plaćanje: $_paymentMethod.',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              if (mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
            child: const Text('Završi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthData>();
    if (!auth.isCustomer) {
      return Scaffold(
        appBar: AppBar(title: const Text('Podaci o dostavi')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Prijavite se kao kupac da biste nastavili.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AuthScreen(),
                      ),
                    );
                  },
                  child: const Text('Prijava'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final entries = CartData.items.entries.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Podaci o dostavi')),
      body: entries.isEmpty
          ? const Center(
              child: Text('Korpa je prazna. Dodajte proizvod pre dostave.'),
            )
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      'Podaci za dostavu',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Ime i prezime',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Unesite ime i prezime.';
                        }
                        if (value.trim().length < 3) {
                          return 'Ime mora imati najmanje 3 karaktera.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Telefon',
                        prefixIcon: Icon(Icons.phone_outlined),
                        hintText: '060 123 456',
                      ),
                      validator: (value) {
                        final phone =
                            value?.replaceAll(RegExp(r'\D'), '') ?? '';
                        if (phone.length < 6) {
                          return 'Unesite ispravan broj telefona.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Adresa',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 5) {
                          return 'Unesite adresu dostave.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _cityController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Grad',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Unesite grad.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Napomena (opciono)',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Pregled narudžbine',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Način plaćanja',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    RadioGroup<String>(
                      groupValue: _paymentMethod,
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _paymentMethod = value);
                        }
                      },
                      child: Column(
                        children: [
                          const RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            value: 'Plaćanje pouzećem',
                            title: Text('Plaćanje pouzećem'),
                            secondary: Icon(Icons.local_shipping_outlined),
                          ),
                          const RadioListTile<String>(
                            contentPadding: EdgeInsets.zero,
                            value: 'PayPal (demo)',
                            title: Text('PayPal'),
                            subtitle: Text(
                              'Demo prikaz — stvarna naplata nije povezana.',
                            ),
                            secondary: Icon(
                              Icons.account_balance_wallet_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      color: Theme.of(context).cardColor,
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            for (final entry in entries) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${entry.key.name} × ${entry.value}',
                                    ),
                                  ),
                                  Text(
                                    entry.key.price,
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.color,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Ukupno',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${CartData.totalPrice} RSD',
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: AppColors.ivory,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: _submitOrder,
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Potvrdi narudžbinu'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
