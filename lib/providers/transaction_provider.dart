// مقدم خدمة المعاملات
import 'package:flutter/foundation.dart';
import '../models/index.dart';
import '../services/database_service.dart';

class TransactionProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _filterType = 'all'; // all, income, expense, salary
  String _filterCurrency = 'all'; // all, USD, IQD
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get filterType => _filterType;
  String get filterCurrency => _filterCurrency;
  DateTime? get filterStartDate => _filterStartDate;
  DateTime? get filterEndDate => _filterEndDate;

  // المعاملات المفلترة
  List<Transaction> get filteredTransactions {
    return _transactions.where((transaction) {
      if (_filterType != 'all' && transaction.type != _filterType) return false;
      if (_filterCurrency != 'all' && transaction.currency != _filterCurrency) return false;
      if (_filterStartDate != null && transaction.dateTime.isBefore(_filterStartDate!)) return false;
      if (_filterEndDate != null && transaction.dateTime.isAfter(_filterEndDate!)) return false;
      return true;
    }).toList();
  }

  // إحصائيات سريعة
  double get totalIncomeUSD => _getTotalByTypeAndCurrency(AppConstants.transactionTypeIncome, AppConstants.currencyUSD);
  double get totalExpenseUSD => _getTotalByTypeAndCurrency(AppConstants.transactionTypeExpense, AppConstants.currencyUSD);
  double get totalSalaryUSD => _getTotalByTypeAndCurrency(AppConstants.transactionTypeSalary, AppConstants.currencyUSD);
  double get balanceUSD => totalIncomeUSD - totalExpenseUSD - totalSalaryUSD;

  double get totalIncomeIQD => _getTotalByTypeAndCurrency(AppConstants.transactionTypeIncome, AppConstants.currencyIQD);
  double get totalExpenseIQD => _getTotalByTypeAndCurrency(AppConstants.transactionTypeExpense, AppConstants.currencyIQD);
  double get totalSalaryIQD => _getTotalByTypeAndCurrency(AppConstants.transactionTypeSalary, AppConstants.currencyIQD);
  double get balanceIQD => totalIncomeIQD - totalExpenseIQD - totalSalaryIQD;

  double _getTotalByTypeAndCurrency(String type, String currency) {
    return _transactions
        .where((t) => t.type == type && t.currency == currency)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  // تحميل المعاملات
  Future<void> loadTransactions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await _databaseService.getAllTransactions(orderBy: 'dateTime DESC');
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // إضافة معاملة جديدة
  Future<bool> addTransaction(Transaction transaction) async {
    try {
      final id = await _databaseService.insertTransaction(transaction);
      final newTransaction = transaction.copyWith(id: id);
      _transactions.insert(0, newTransaction);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // تحديث معاملة
  Future<bool> updateTransaction(Transaction transaction) async {
    try {
      await _databaseService.updateTransaction(transaction);
      final index = _transactions.indexWhere((t) => t.id == transaction.id);
      if (index != -1) {
        _transactions[index] = transaction;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // حذف معاملة
  Future<bool> deleteTransaction(int id) async {
    try {
      await _databaseService.deleteTransaction(id);
      _transactions.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // تعيين فلاتر
  void setFilterType(String type) {
    _filterType = type;
    notifyListeners();
  }

  void setFilterCurrency(String currency) {
    _filterCurrency = currency;
    notifyListeners();
  }

  void setFilterDateRange(DateTime? start, DateTime? end) {
    _filterStartDate = start;
    _filterEndDate = end;
    notifyListeners();
  }

  void clearFilters() {
    _filterType = 'all';
    _filterCurrency = 'all';
    _filterStartDate = null;
    _filterEndDate = null;
    notifyListeners();
  }

  // الحصول على معاملة بالـ ID
  Transaction? getTransactionById(int id) {
    try {
      return _transactions.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // مسح الخطأ
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // تصدير البيانات للنسخ الاحتياطي
  List<Map<String, dynamic>> exportTransactions() {
    return _transactions.map((t) => t.toJson()).toList();
  }

  // استيراد البيانات من النسخ الاحتياطي
  Future<void> importTransactions(List<dynamic> jsonList) async {
    _isLoading = true;
    notifyListeners();

    try {
      for (final json in jsonList) {
        final transaction = Transaction.fromJson(json as Map<String, dynamic>);
        await _databaseService.insertTransaction(transaction);
      }
      await loadTransactions();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}