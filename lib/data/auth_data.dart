import 'dart:convert';

import 'package:cvecara/models/app_user.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthData extends ChangeNotifier {
  AuthData() {
    _ready = _loadLocalData();
  }

  static const _customersStorageKey = 'registered_customers';
  late final Future<void> _ready;
  final Map<String, Map<String, String>> _customers = {};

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

  Future<void> _loadLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    final storedCustomers = prefs.getString(_customersStorageKey);
    if (storedCustomers == null) {
      _customers['kupac@bloom.rs'] = {
        'name': 'Demo kupac',
        'password': 'Kupac123',
      };
    } else {
      final decodedCustomers = jsonDecode(storedCustomers);
      if (decodedCustomers is! List) {
        throw const FormatException(
          'Sačuvani nalozi nisu u ispravnom formatu.',
        );
      }
      for (final decodedCustomer in decodedCustomers) {
        if (decodedCustomer is! Map<String, dynamic> ||
            decodedCustomer['email'] is! String ||
            decodedCustomer['name'] is! String ||
            decodedCustomer['password'] is! String) {
          throw const FormatException('Podaci sačuvanog naloga nisu ispravni.');
        }
        _customers[decodedCustomer['email'] as String] = {
          'name': decodedCustomer['name'] as String,
          'password': decodedCustomer['password'] as String,
        };
      }
    }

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

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _ready;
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

    final customer = {'name': name.trim(), 'password': password};
    final updatedCustomers = Map<String, Map<String, String>>.from(_customers)
      ..[normalizedEmail] = customer;
    try {
      await _saveCustomers(updatedCustomers);
    } on AuthPersistenceException catch (error) {
      return error.toString();
    }
    _customers[normalizedEmail] = customer;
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
    await _ready;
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

  Future<void> removeCustomer(String email) async {
    if (email == _user.email) return;
    await _ready;
    _customers.remove(email);
    await _saveCustomers(_customers);
    notifyListeners();
  }

  Future<void> _saveCustomers(
    Map<String, Map<String, String>> customers,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setString(
        _customersStorageKey,
        jsonEncode([
          for (final entry in customers.entries)
            {
              'email': entry.key,
              'name': entry.value['name'],
              'password': entry.value['password'],
            },
        ]),
      );
      if (!saved) {
        throw const AuthPersistenceException('Čuvanje naloga nije potvrđeno.');
      }
    } on AuthPersistenceException {
      rethrow;
    } on Exception catch (error) {
      throw AuthPersistenceException(error);
    }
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

class AuthPersistenceException implements Exception {
  const AuthPersistenceException(this.cause);

  final Object cause;

  @override
  String toString() => 'Nalog nije sačuvan na ovom uređaju: $cause';
}
