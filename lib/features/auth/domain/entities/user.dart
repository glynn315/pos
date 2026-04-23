import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String name;
  final String email;
  final String role;
  final int? tenantId;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.tenantId,
  });

  bool get isOwner => role == 'owner';
  bool get isAdmin => role == 'owner' || role == 'admin';
  bool get isManager => isAdmin || role == 'manager';

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  String get roleLabel {
    switch (role) {
      case 'owner':
        return 'Owner';
      case 'admin':
        return 'Admin';
      case 'manager':
        return 'Manager';
      case 'cashier':
        return 'Cashier';
      case 'super_admin':
        return 'Super Admin';
      default:
        return role;
    }
  }

  @override
  List<Object?> get props => [id, name, email, role, tenantId];
}
