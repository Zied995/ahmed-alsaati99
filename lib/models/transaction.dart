// نماذج البيانات - معاملة مالية
import 'package:intl/intl.dart';
import '../utils/constants.dart';

class Transaction {
  final int? id;
  final String type; // 'income', 'expense', 'salary'
  final double amount;
  final String currency; // 'USD', 'IQD'
  final String? description;
  final DateTime dateTime;
  final String? category;
  final String? employeeId; // للرواتب
  final DateTime createdAt;
  final DateTime updatedAt;

  Transaction({
    this.id,
    required this.type,
    required this.amount,
    required this.currency,
    this.description,
    required this.dateTime,
    this.category,
    this.employeeId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // نسخ مع تحديث
  Transaction copyWith({
    int? id,
    String? type,
    double? amount,
    String? currency,
    String? description,
    DateTime? dateTime,
    String? category,
    String? employeeId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      category: category ?? this.category,
      employeeId: employeeId ?? this.employeeId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // تحويل إلى Map لقاعدة البيانات
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'currency': currency,
      'description': description,
      'dateTime': dateTime.millisecondsSinceEpoch,
      'category': category,
      'employeeId': employeeId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  // إنشاء من Map
  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      currency: map['currency'] as String,
      description: map['description'] as String?,
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime'] as int),
      category: map['category'] as String?,
      employeeId: map['employeeId'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }

  // تحويل إلى JSON للنسخ الاحتياطي
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'currency': currency,
      'description': description,
      'dateTime': dateTime.toIso8601String(),
      'category': category,
      'employeeId': employeeId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // إنشاء من JSON
  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as int?,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      description: json['description'] as String?,
      dateTime: DateTime.parse(json['dateTime'] as String),
      category: json['category'] as String?,
      employeeId: json['employeeId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  // تنسيق المبلغ للعرض
  String getFormattedAmount({bool showCurrency = true}) {
    final decimals = AppConstants.currencyDecimals[currency] ?? 2;
    final symbol = AppConstants.currencySymbols[currency] ?? '';
    final formatter = NumberFormat('#,##0.${'0' * decimals}', 'ar');
    final formatted = formatter.format(amount);
    return showCurrency ? '$formatted $symbol' : formatted;
  }

  // تنسيق التاريخ
  String getFormattedDate({String locale = 'ar'}) {
    final formatter = DateFormat('yyyy/MM/dd', locale);
    return formatter.format(dateTime);
  }

  // تنسيق الوقت
  String getFormattedTime({String locale = 'ar'}) {
    final formatter = DateFormat('HH:mm', locale);
    return formatter.format(dateTime);
  }

  // تنسيق التاريخ والوقت كاملاً
  String getFormattedDateTime({String locale = 'ar'}) {
    final formatter = DateFormat('yyyy/MM/dd HH:mm', locale);
    return formatter.format(dateTime);
  }

  // التحقق إذا كان دخل
  bool get isIncome => type == AppConstants.transactionTypeIncome;
  
  // التحقق إذا كان مصروف
  bool get isExpense => type == AppConstants.transactionTypeExpense;
  
  // التحقق إذا كان راتب
  bool get isSalary => type == AppConstants.transactionTypeSalary;

  // الحصول على لون النوع
  String get typeColor {
    switch (type) {
      case AppConstants.transactionTypeIncome:
        return 'success';
      case AppConstants.transactionTypeExpense:
        return 'error';
      case AppConstants.transactionTypeSalary:
        return 'warning';
      default:
        return 'primary';
    }
  }

  // الحصول على أيقونة النوع
  String get typeIcon {
    switch (type) {
      case AppConstants.transactionTypeIncome:
        return 'arrow_downward';
      case AppConstants.transactionTypeExpense:
        return 'arrow_upward';
      case AppConstants.transactionTypeSalary:
        return 'payments';
      default:
        return 'attach_money';
    }
  }

  // الحصول على نص النوع بالعربية
  String get typeLabelAr {
    switch (type) {
      case AppConstants.transactionTypeIncome:
        return 'داخل';
      case AppConstants.transactionTypeExpense:
        return 'خارج';
      case AppConstants.transactionTypeSalary:
        return 'راتب';
      default:
        return 'معاملة';
    }
  }

  @override
  String toString() {
    return 'Transaction(id: $id, type: $type, amount: $amount, currency: $currency, dateTime: $dateTime)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Transaction && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}