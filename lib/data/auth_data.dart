import 'package:cvecara/models/app_user.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthData extends ChangeNotifier {
  AuthData() {
    _loadSession();
  }

  static final Map<String, Map<String, String>> _customers = {
    'kupac@bloom.rs': {'name': 'Demo kupac', 'password': 'Kupac123'},
  };

  AppUser _user = const AppUser(name: 'Gost', email: '', role: AppRole.guest);
  bool _isDarkMode = false;

  AppUser get user => _user;
  bool get isDarkMode => _isDarkMode;
  bool get isAuthenticated => _user.role != AppRole.guest;
  bool get isCustomer => _user.role == AppRole.customer;
  bool get isAdmin => _user.role == AppRole.admin;
  List<AppUser> get customers => _customers.entries
      .map(
        (entry) => AppUser(
          name: entry.value['name']!,
          email: entry.key,
          role: AppRole.customer,
        ),
      )
      .toList(growable: false);

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('dark_mode') ?? false;
    final role = prefs.getString('auth_role');
    final name = prefs.getString('auth_name') ?? 'Kupac';
    final email = prefs.getString('auth_email') ?? '';

    if (role == 'admin') {
      _user = AppUser(name: name, email: email, role: AppRole.admin);
      notifyListeners();
    } else if (role == 'customer') {
      _user = AppUser(name: name, email: email, role: AppRole.customer);
      notifyListeners();
    } else {
      notifyListeners();
    }
  }

  Future<void> toggleTheme(bool isDarkMode) async {
    _isDarkMode = isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', isDarkMode);
  }

  String? register({
    required String name,
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();

    if (name.trim().length < 3) {
      return 'Ime mora imati najmanje 3 karaktera.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalizedEmail)) {
      return 'Unesite ispravnu email adresu.';
    }
    if (password.length < 8 ||
        !password.contains(RegExp(r'[A-Z]')) ||
        !password.contains(RegExp(r'[0-9]'))) {
      return 'Lozinka mora imati najmanje 8 karaktera, veliko slovo i broj.';
    }
    if (_customers.containsKey(normalizedEmail)) {
      return 'Nalog sa ovom email adresom već postoji.';
    }

    _customers[normalizedEmail] = {'name': name.trim(), 'password': password};
    _setSession(
      AppUser(
        name: name.trim(),
        email: normalizedEmail,
        role: AppRole.customer,
      ),
    );
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail == 'admin@bloom.rs' && password == 'Admin123') {
      _setSession(
        const AppUser(
          name: 'Administrator',
          email: 'admin@bloom.rs',
          role: AppRole.admin,
        ),
      );
      return null;
    }

    final customer = _customers[normalizedEmail];
    if (customer == null || customer['password'] != password) {
      return 'Email ili lozinka nisu ispravni.';
    }

    _setSession(
      AppUser(
        name: customer['name']!,
        email: normalizedEmail,
        role: AppRole.customer,
      ),
    );
    return null;
  }

  void _setSession(AppUser user) {
    _user = user;
    notifyListeners();
    _persistSession(user);
  }

  Future<void> _persistSession(AppUser user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_role', user.role.name);
      await prefs.setString('auth_name', user.name);
      await prefs.setString('auth_email', user.email);
    } catch (_) {
      // The in-memory session remains usable if local persistence is unavailable.
    }
  }

  void updateName(String name) {
    if (name.trim().length < 3 || _user.isGuest) return;
    _setSession(
      AppUser(name: name.trim(), email: _user.email, role: _user.role),
    );
  }

  void removeCustomer(String email) {
    if (email == _user.email) return;
    _customers.remove(email);
    notifyListeners();
  }

  Future<void> logout() async {
    _user = const AppUser(name: 'Gost', email: '', role: AppRole.guest);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_role');
      await prefs.remove('auth_name');
      await prefs.remove('auth_email');
    } catch (_) {
      // The in-memory logout remains effective if local persistence fails.
    }
  }
}
