enum AppRole { guest, customer, admin }

class AppUser {
  const AppUser({required this.name, required this.email, required this.role});

  final String name;
  final String email;
  final AppRole role;

  bool get isGuest => role == AppRole.guest;
  bool get isCustomer => role == AppRole.customer;
  bool get isAdmin => role == AppRole.admin;
}
