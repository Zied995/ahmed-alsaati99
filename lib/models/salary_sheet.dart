// نماذج البيانات - ورقة رواتب (منشيت)
import 'package:intl/intl.dart';
import 'employee.dart';
import '../utils/constants.dart';

class SalarySheetItem {
  final int? id;
  final int salarySheetId;
  final int employeeId;
  final String employeeName;
  final String? employeePosition;
  final double baseSalary;
  final double allowances; // بدلات
  final double deductions; // استقطاعات
  final double netSalary; // صافي الراتب
  final String currency;
  final String? notes;
  final bool isPaid;
  final DateTime? paidDate;

  SalarySheetItem({
    this.id,
    required this.salarySheetId,
    required this.employeeId,
    required this.employeeName,
    this.employeePosition,
    required this.baseSalary,
    this.allowances = 0,
    this.deductions = 0,
    required this.netSalary,
    required this.currency,
    this.notes,
    this.isPaid = false,
    this.paidDate,
  });

  SalarySheetItem copyWith({
    int? id,
    int? salarySheetId,
    int? employeeId,
    String? employeeName,
    String? employeePosition,
    double? baseSalary,
    double? allowances,
    double? deductions,
    double? netSalary,
    String? currency,
    String? notes,
    bool? isPaid,
    DateTime? paidDate,
  }) {
    return SalarySheetItem(
      id: id ?? this.id,
      salarySheetId: salarySheetId ?? this.salarySheetId,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      employeePosition: employeePosition ?? this.employeePosition,
      baseSalary: baseSalary ?? this.baseSalary,
      allowances: allowances ?? this.allowances,
      deductions: deductions ?? this.deductions,
      netSalary: netSalary ?? this.netSalary,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      isPaid: isPaid ?? this.isPaid,
      paidDate: paidDate ?? this.paidDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'salarySheetId': salarySheetId,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'employeePosition': employeePosition,
      'baseSalary': baseSalary,
      'allowances': allowances,
      'deductions': deductions,
      'netSalary': netSalary,
      'currency': currency,
      'notes': notes,
      'isPaid': isPaid ? 1 : 0,
      'paidDate': paidDate?.millisecondsSinceEpoch,
    };
  }

  factory SalarySheetItem.fromMap(Map<String, dynamic> map) {
    return SalarySheetItem(
      id: map['id'] as int?,
      salarySheetId: map['salarySheetId'] as int,
      employeeId: map['employeeId'] as int,
      employeeName: map['employeeName'] as String,
      employeePosition: map['employeePosition'] as String?,
      baseSalary: (map['baseSalary'] as num).toDouble(),
      allowances: (map['allowances'] as num).toDouble(),
      deductions: (map['deductions'] as num).toDouble(),
      netSalary: (map['netSalary'] as num).toDouble(),
      currency: map['currency'] as String,
      notes: map['notes'] as String?,
      isPaid: (map['isPaid'] as int) == 1,
      paidDate: map['paidDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['paidDate'] as int)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'salarySheetId': salarySheetId,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'employeePosition': employeePosition,
      'baseSalary': baseSalary,
      'allowances': allowances,
      'deductions': deductions,
      'netSalary': netSalary,
      'currency': currency,
      'notes': notes,
      'isPaid': isPaid,
      'paidDate': paidDate?.toIso8601String(),
    };
  }

  factory SalarySheetItem.fromJson(Map<String, dynamic> json) {
    return SalarySheetItem(
      id: json['id'] as int?,
      salarySheetId: json['salarySheetId'] as int,
      employeeId: json['employeeId'] as int,
      employeeName: json['employeeName'] as String,
      employeePosition: json['employeePosition'] as String?,
      baseSalary: (json['baseSalary'] as num).toDouble(),
      allowances: (json['allowances'] as num).toDouble(),
      deductions: (json['deductions'] as num).toDouble(),
      netSalary: (json['netSalary'] as num).toDouble(),
      currency: json['currency'] as String,
      notes: json['notes'] as String?,
      isPaid: json['isPaid'] as bool,
      paidDate: json['paidDate'] != null
          ? DateTime.parse(json['paidDate'] as String)
          : null,
    );
  }

  String getFormattedBaseSalary() {
    final decimals = AppConstants.currencyDecimals[currency] ?? 2;
    final symbol = AppConstants.currencySymbols[currency] ?? '';
    return '${NumberFormat('#,##0.${'0' * decimals}', 'ar').format(baseSalary)} $symbol';
  }

  String getFormattedAllowances() {
    final decimals = AppConstants.currencyDecimals[currency] ?? 2;
    final symbol = AppConstants.currencySymbols[currency] ?? '';
    return '${NumberFormat('#,##0.${'0' * decimals}', 'ar').format(allowances)} $symbol';
  }

  String getFormattedDeductions() {
    final decimals = AppConstants.currencyDecimals[currency] ?? 2;
    final symbol = AppConstants.currencySymbols[currency] ?? '';
    return '${NumberFormat('#,##0.${'0' * decimals}', 'ar').format(deductions)} $symbol';
  }

  String getFormattedNetSalary() {
    final decimals = AppConstants.currencyDecimals[currency] ?? 2;
    final symbol = AppConstants.currencySymbols[currency] ?? '';
    return '${NumberFormat('#,##0.${'0' * decimals}', 'ar').format(netSalary)} $symbol';
  }
}

class SalarySheet {
  final int? id;
  final String title;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String currency;
  final String? notes;
  final List<SalarySheetItem> items;
  final bool isFinalized;

  SalarySheet({
    this.id,
    required this.title,
    required this.periodStart,
    required this.periodEnd,
    required this.currency,
    this.notes,
    this.items = const [],
    this.isFinalized = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  SalarySheet copyWith({
    int? id,
    String? title,
    DateTime? periodStart,
    DateTime? periodEnd,
    String? currency,
    String? notes,
    List<SalarySheetItem>? items,
    bool? isFinalized,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SalarySheet(
      id: id ?? this.id,
      title: title ?? this.title,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      currency: currency ?? this.currency,
      notes: notes ?? this.notes,
      items: items ?? this.items,
      isFinalized: isFinalized ?? this.isFinalized,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'periodStart': periodStart.millisecondsSinceEpoch,
      'periodEnd': periodEnd.millisecondsSinceEpoch,
      'currency': currency,
      'notes': notes,
      'isFinalized': isFinalized ? 1 : 0,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory SalarySheet.fromMap(Map<String, dynamic> map) {
    return SalarySheet(
      id: map['id'] as int?,
      title: map['title'] as String,
      periodStart: DateTime.fromMillisecondsSinceEpoch(map['periodStart'] as int),
      periodEnd: DateTime.fromMillisecondsSinceEpoch(map['periodEnd'] as int),
      currency: map['currency'] as String,
      notes: map['notes'] as String?,
      isFinalized: (map['isFinalized'] as int) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
      items: [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'periodStart': periodStart.toIso8601String(),
      'periodEnd': periodEnd.toIso8601String(),
      'currency': currency,
      'notes': notes,
      'isFinalized': isFinalized,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  factory SalarySheet.fromJson(Map<String, dynamic> json) {
    return SalarySheet(
      id: json['id'] as int?,
      title: json['title'] as String,
      periodStart: DateTime.parse(json['periodStart'] as String),
      periodEnd: DateTime.parse(json['periodEnd'] as String),
      currency: json['currency'] as String,
      notes: json['notes'] as String?,
      isFinalized: json['isFinalized'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      items: (json['items'] as List<dynamic>?)
          ?.map((e) => SalarySheetItem.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  String getPeriodLabel({String locale = 'ar'}) {
    final formatter = DateFormat('MMMM yyyy', locale);
    return '${formatter.format(periodStart)} - ${formatter.format(periodEnd)}';
  }

  double getTotalBaseSalary() {
    return items.fold(0, (sum, item) => sum + item.baseSalary);
  }

  double getTotalAllowances() {
    return items.fold(0, (sum, item) => sum + item.allowances);
  }

  double getTotalDeductions() {
    return items.fold(0, (sum, item) => sum + item.deductions);
  }

  double getTotalNetSalary() {
    return items.fold(0, (sum, item) => sum + item.netSalary);
  }

  int getPaidCount() {
    return items.where((item) => item.isPaid).length;
  }

  int getUnpaidCount() {
    return items.where((item) => !item.isPaid).length;
  }

  String getFormattedTotalNetSalary() {
    final decimals = AppConstants.currencyDecimals[currency] ?? 2;
    final symbol = AppConstants.currencySymbols[currency] ?? '';
    return '${NumberFormat('#,##0.${'0' * decimals}', 'ar').format(getTotalNetSalary())} $symbol';
  }

  @override
  String toString() {
    return 'SalarySheet(id: $id, title: $title, period: ${periodStart} - ${periodEnd})';
  }
}