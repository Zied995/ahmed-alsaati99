// نماذج البيانات - موظف
import '../utils/constants.dart';

class Employee {
  final int? id;
  final String name;
  final String? position;
  final double baseSalary;
  final String currency; // 'USD', 'IQD'
  final String? phone;
  final String? email;
  final String? address;
  final DateTime hireDate;
  final bool isActive;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Employee({
    this.id,
    required this.name,
    this.position,
    required this.baseSalary,
    required this.currency,
    this.phone,
    this.email,
    this.address,
    required this.hireDate,
    this.isActive = true,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Employee copyWith({
    int? id,
    String? name,
    String? position,
    double? baseSalary,
    String? currency,
    String? phone,
    String? email,
    String? address,
    DateTime? hireDate,
    bool? isActive,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      baseSalary: baseSalary ?? this.baseSalary,
      currency: currency ?? this.currency,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      hireDate: hireDate ?? this.hireDate,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'position': position,
      'baseSalary': baseSalary,
      'currency': currency,
      'phone': phone,
      'email': email,
      'address': address,
      'hireDate': hireDate.millisecondsSinceEpoch,
      'isActive': isActive ? 1 : 0,
      'notes': notes,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'] as int?,
      name: map['name'] as String,
      position: map['position'] as String?,
      baseSalary: (map['baseSalary'] as num).toDouble(),
      currency: map['currency'] as String,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      address: map['address'] as String?,
      hireDate: DateTime.fromMillisecondsSinceEpoch(map['hireDate'] as int),
      isActive: (map['isActive'] as int) == 1,
      notes: map['notes'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'position': position,
      'baseSalary': baseSalary,
      'currency': currency,
      'phone': phone,
      'email': email,
      'address': address,
      'hireDate': hireDate.toIso8601String(),
      'isActive': isActive,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as int?,
      name: json['name'] as String,
      position: json['position'] as String?,
      baseSalary: (json['baseSalary'] as num).toDouble(),
      currency: json['currency'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      hireDate: DateTime.parse(json['hireDate'] as String),
      isActive: json['isActive'] as bool,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  String getFormattedSalary() {
    final decimals = AppConstants.currencyDecimals[currency] ?? 2;
    final symbol = AppConstants.currencySymbols[currency] ?? '';
    return '${NumberFormat('#,##0.${'0' * decimals}', 'ar').format(baseSalary)} $symbol';
  }

  @override
  String toString() {
    return 'Employee(id: $id, name: $name, baseSalary: $baseSalary $currency)';
  }
}