import '../enums/app_enums.dart';

class Outlet {
  final String id;
  final String name;
  final String? address;
  final String? phone;
  final bool isActive;
  final DateTime createdAt;

  Outlet({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    this.isActive = true,
    required this.createdAt,
  });

  factory Outlet.fromJson(Map<String, dynamic> json) {
    return Outlet(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Staff {
  final String id;
  final String outletId;
  final String fullName;
  final StaffRole role;
  final bool isActive;
  final DateTime createdAt;

  Staff({
    required this.id,
    required this.outletId,
    required this.fullName,
    this.role = StaffRole.cashier,
    this.isActive = true,
    required this.createdAt,
  });

  factory Staff.fromJson(Map<String, dynamic> json) {
    return Staff(
      id: json['id'] as String,
      outletId: json['outlet_id'] as String,
      fullName: json['full_name'] as String,
      role: StaffRoleExt.fromValue(json['role'] as String),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'outlet_id': outletId,
      'full_name': fullName,
      'role': role.value,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Customer {
  final String id;
  final String? fullName;
  final String? phone;
  final int loyaltyPoints;
  final DateTime createdAt;

  Customer({
    required this.id,
    this.fullName,
    this.phone,
    this.loyaltyPoints = 0,
    required this.createdAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      loyaltyPoints: json['loyalty_points'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone': phone,
      'loyalty_points': loyaltyPoints,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
