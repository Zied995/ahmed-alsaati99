// مقدم خدمة الموظفين
import 'package:flutter/foundation.dart';
import '../models/index.dart';
import '../services/database_service.dart';

class EmployeeProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  
  List<Employee> _employees = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Employee> get employees => _employees;
  List<Employee> get activeEmployees => _employees.where((e) => e.isActive).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // تحميل الموظفين
  Future<void> loadEmployees() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _employees = await _databaseService.getAllEmployees(activeOnly: false);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // إضافة موظف جديد
  Future<bool> addEmployee(Employee employee) async {
    try {
      final id = await _databaseService.insertEmployee(employee);
      final newEmployee = employee.copyWith(id: id);
      _employees.add(newEmployee);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // تحديث موظف
  Future<bool> updateEmployee(Employee employee) async {
    try {
      await _databaseService.updateEmployee(employee);
      final index = _employees.indexWhere((e) => e.id == employee.id);
      if (index != -1) {
        _employees[index] = employee;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // حذف موظف (تعطيل بدلاً من الحذف الفعلي)
  Future<bool> deleteEmployee(int id) async {
    try {
      // يمكن إما الحذف الفعلي أو تعطيل الموظف
      final employee = _employees.firstWhere((e) => e.id == id);
      final updatedEmployee = employee.copyWith(isActive: false);
      await _databaseService.updateEmployee(updatedEmployee);
      
      final index = _employees.indexWhere((e) => e.id == id);
      if (index != -1) {
        _employees[index] = updatedEmployee;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // الحصول على موظف بالـ ID
  Employee? getEmployeeById(int id) {
    try {
      return _employees.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  // البحث عن موظفين بالاسم
  List<Employee> searchEmployees(String query) {
    if (query.isEmpty) return activeEmployees;
    final lowerQuery = query.toLowerCase();
    return activeEmployees.where((e) => 
      e.name.toLowerCase().contains(lowerQuery) ||
      (e.position?.toLowerCase().contains(lowerQuery) ?? false)
    ).toList();
  }

  // تصدير البيانات للنسخ الاحتياطي
  List<Map<String, dynamic>> exportEmployees() {
    return _employees.map((e) => e.toJson()).toList();
  }

  // استيراد البيانات من النسخ الاحتياطي
  Future<void> importEmployees(List<dynamic> jsonList) async {
    _isLoading = true;
    notifyListeners();

    try {
      for (final json in jsonList) {
        final employee = Employee.fromJson(json as Map<String, dynamic>);
        await _databaseService.insertEmployee(employee);
      }
      await loadEmployees();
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