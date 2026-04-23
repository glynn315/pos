import 'package:equatable/equatable.dart';

class Employee extends Equatable {
  final int id;
  final String name;
  final String email;
  final String role;
  final bool isActive;
  final DateTime? createdAt;

  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.isActive = true,
    this.createdAt,
  });

  String get roleLabel {
    switch (role) {
      case 'manager':
        return 'Manager';
      case 'cashier':
        return 'Cashier';
      default:
        return role;
    }
  }

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  List<Object?> get props => [id, name, email, role, isActive];
}
