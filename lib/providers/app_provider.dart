// مقدم خدمة التطبيق الرئيسي
import 'package:flutter/material.dart';
import '../utils/app_router.dart';

class AppProvider extends ChangeNotifier {
  final GlobalKey<NavigatorState> navigatorKey = NavigationKeys.navigatorKey;
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // تهيئة الخدمات الأساسية هنا
      await Future.delayed(const Duration(milliseconds: 500));
      _isInitialized = true;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // التنقل إلى شاشة مع تمرير المعلمات
  Future<T?> navigateTo<T extends Object?>(String routeName, {Object? arguments}) {
    return navigatorKey.currentState?.pushNamed(routeName, arguments: arguments);
  }

  // استبدال الشاشة الحالية
  Future<T?> navigateReplacement<T extends Object?, TO extends Object?>(
    String routeName, {Object? arguments, TO? result}) {
    return navigatorKey.currentState?.pushReplacementNamed(
      routeName, 
      arguments: arguments,
      result: result,
    );
  }

  // التنقل وإزالة جميع الشاشات السابقة
  Future<T?> navigateAndClearStack<T extends Object?>(
    String routeName, {Object? arguments}) {
    return navigatorKey.currentState?.pushNamedAndRemoveUntil(
      routeName, 
      (route) => false,
      arguments: arguments,
    );
  }

  // الرجوع للخلف
  void goBack<T extends Object?>([T? result]) {
    navigatorKey.currentState?.pop(result);
  }

  // عرض SnackBar
  void showSnackBar(String message, {Color? backgroundColor, Duration? duration}) {
    NavigationKeys.scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration ?? const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // عرض SnackBar نجاح
  void showSuccessSnackBar(String message) {
    showSnackBar(message, backgroundColor: const Color(0xFF10B981));
  }

  // عرض SnackBar خطأ
  void showErrorSnackBar(String message) {
    showSnackBar(message, backgroundColor: const Color(0xFFEF4444), duration: const Duration(seconds: 5));
  }

  // عرض SnackBar تحذير
  void showWarningSnackBar(String message) {
    showSnackBar(message, backgroundColor: const Color(0xFFF59E0B));
  }
}