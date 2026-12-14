import 'package:cvecara/consts/app_colors.dart';
import 'package:cvecara/data/auth_data.dart';
import 'package:cvecara/models/app_user.dart';
import 'package:cvecara/screens/admin_screen.dart';
import 'package:cvecara/screens/auth_screen.dart';
import 'package:cvecara/screens/orders_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthData>();
    final user = auth.user;

    if (user.isGuest) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nalog')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_outline,
                  size: 72,
                  color: AppColors.mutedInk,
                ),
                const SizedBox(height: 16),
                Text(
                  'Niste prijavljeni',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Prijavite se ili napravite nalog za kupovinu.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AuthScreen(),
                      ),
                    );
                  },
                  child: const Text('Prijavi se'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const AuthScreen(initialRegistration: true),
                      ),
                    );
                  },
                  child: const Text('Registruj se'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Moj nalog')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            color: Theme.of(context).cardColor,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.rose,
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              title: Text(user.name),
              subtitle: Text(
                user.role == AppRole.admin ? 'Administrator' : user.email,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Tamna tema'),
            value: auth.isDarkMode,
            onChanged: auth.toggleTheme,
          ),
          if (user.isCustomer) ...[
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Upravljanje profilom'),
              onTap: () => _showProfileDialog(context, auth),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined),
              title: const Text('Moje porudžbine'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const OrdersScreen()),
                );
              },
            ),
          ],
          if (user.isAdmin)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_outlined),
              title: const Text('Administratorski panel'),
              subtitle: const Text('Proizvodi, korisnici i porudžbine'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AdminScreen()),
                );
              },
            ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Odjavi se'),
            onTap: () async {
              await auth.logout();
            },
          ),
        ],
      ),
    );
  }

  void _showProfileDialog(BuildContext context, AuthData auth) {
    final controller = TextEditingController(text: auth.user.name);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izmena profila'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Ime i prezime'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Otkaži'),
          ),
          FilledButton(
            onPressed: () {
              auth.updateName(controller.text);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
            child: const Text('Sačuvaj'),
          ),
        ],
      ),
    );
  }
}
