// مقدم خدمة أوراق الرواتب
import 'package:flutter/foundation.dart';
import '../models/index.dart';
import '../services/database_service.dart';

class SalarySheetProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<SalarySheet> _salarySheets = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SalarySheet> get salarySheets => _salarySheets;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // تحميل أوراق الرواتب
  Future<void> loadSalarySheets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _salarySheets = await _databaseService.getAllSalarySheets();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // إضافة ورقة رواتب جديدة
  Future<bool> addSalarySheet(SalarySheet salarySheet) async {
    try {
      final id = await _databaseService.insertSalarySheet(salarySheet);
      final newSheet = salarySheet.copyWith(id: id);
      _salarySheets.insert(0, newSheet);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // تحديث ورقة رواتب
  Future<bool> updateSalarySheet(SalarySheet salarySheet) async {
    try {
      await _databaseService.updateSalarySheet(salarySheet);
      final index = _salarySheets.indexWhere((s) => s.id == salarySheet.id);
      if (index != -1) {
        _salarySheets[index] = salarySheet;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // حذف ورقة رواتب
  Future<bool> deleteSalarySheet(int id) async {
    try {
      await _databaseService.deleteSalarySheet(id);
      _salarySheets.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // الحصول على ورقة رواتب بالـ ID
  Future<SalarySheet?> getSalarySheet(int id) async {
    try {
      return await _databaseService.getSalarySheet(id);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // إنشاء ورقة رواتب من قائمة موظفين
  SalarySheet createSalarySheetFromEmployees({
    required String title,
    required DateTime periodStart,
    required DateTime periodEnd,
    required String currency,
    required List<Employee> employees,
    String? notes,
  }) {
    final items = employees.where((e) => e.isActive && e.currency == currency).map((employee) {
      return SalarySheetItem(
        salarySheetId: 0, // سيتم تعيينه عند الحفظ
        employeeId: employee.id ?? 0,
        employeeName: employee.name,
        employeePosition: employee.position,
        baseSalary: employee.baseSalary,
        allowances: 0,
        deductions: 0,
        netSalary: employee.baseSalary,
        currency: currency,
      );
    }).toList();

    return SalarySheet(
      title: title,
      periodStart: periodStart,
      periodEnd: periodEnd,
      currency: currency,
      notes: notes,
      items: items,
    );
  }

  // تصدير البيانات للنسخ الاحتياطي
  List<Map<String, dynamic>> exportSalarySheets() {
    return _salarySheets.map((s) => s.toJson()).toList();
  }

  // استيراد البيانات من النسخ الاحتياطي
  Future<void> importSalarySheets(List<dynamic> jsonList) async {
    _isLoading = true;
    notifyListeners();

    try {
      for (final json in jsonList) {
        final sheet = SalarySheet.fromJson(json as Map<String, dynamic>);
        await _databaseService.insertSalarySheet(sheet);
      }
      await loadSalarySheets();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // مسح الخطأ
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}