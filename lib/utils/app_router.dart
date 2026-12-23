// موجه التطبيق
import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/main_screen.dart';
import '../screens/add_transaction_screen.dart';
import '../screens/transaction_detail_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/salary_sheet_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/backup_screen.dart';
import '../screens/employees_screen.dart';
import '../utils/constants.dart';

class AppRouter {
  static const String splashRoute = AppConstants.splashRoute;
  static const String mainRoute = AppConstants.mainRoute;
  static const String addTransactionRoute = AppConstants.addTransactionRoute;
  static const String transactionDetailRoute = AppConstants.transactionDetailRoute;
  static const String reportsRoute = AppConstants.reportsRoute;
  static const String salarySheetRoute = AppConstants.salarySheetRoute;
  static const String settingsRoute = AppConstants.settingsRoute;
  static const String backupRoute = AppConstants.backupRoute;
  static const String employeesRoute = AppConstants.employeesRoute;

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splashRoute:
        return _buildRoute(const SplashScreen(), settings);
      case mainRoute:
        return _buildRoute(const MainScreen(), settings);
      case addTransactionRoute:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(AddTransactionScreen(
          transactionToEdit: args?['transaction'],
          initialType: args?['initialType'],
        ), settings);
      case transactionDetailRoute:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(TransactionDetailScreen(
          transactionId: args?['transactionId'],
        ), settings);
      case reportsRoute:
        return _buildRoute(const ReportsScreen(), settings);
      case salarySheetRoute:
        return _buildRoute(const SalarySheetScreen(), settings);
      case settingsRoute:
        return _buildRoute(const SettingsScreen(), settings);
      case backupRoute:
        return _buildRoute(const BackupScreen(), settings);
      case employeesRoute:
        return _buildRoute(const EmployeesScreen(), settings);
      default:
        return _buildRoute(const SplashScreen(), settings);
    }
  }

  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        
        var tween = Tween(begin: begin, end: end)
            .chain(CurveTween(curve: curve));
        
        var offsetAnimation = animation.drive(tween);
        
        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      transitionDuration: AppConstants.animationDurationMedium,
      reverseTransitionDuration: AppConstants.animationDurationShort,
    );
  }

  // الانتقال للخلف مع أنيميشن
  static Route<dynamic> buildBackRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(-1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        
        var tween = Tween(begin: begin, end: end)
            .chain(CurveTween(curve: curve));
        
        var offsetAnimation = animation.drive(tween);
        
        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      transitionDuration: AppConstants.animationDurationMedium,
      reverseTransitionDuration: AppConstants.animationDurationShort,
    );
  }
}

// مفاتيح التنقل العامة
class NavigationKeys {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = 
      GlobalKey<ScaffoldMessengerState>();
}

// دوال مساعدة للتنقل
extension NavigationExtension on BuildContext {
  Future<T?> pushNamed<T extends Object?>(String routeName, {Object? arguments}) {
    return Navigator.of(this).pushNamed(routeName, arguments: arguments);
  }

  Future<T?> pushReplacementNamed<T extends Object?, TO extends Object?>(
    String routeName, {Object? arguments, TO? result}) {
    return Navigator.of(this).pushReplacementNamed(
      routeName, 
      arguments: arguments,
      result: result,
    );
  }

  Future<T?> pushNamedAndRemoveUntil<T extends Object?>(
    String routeName, 
    RoutePredicate predicate, 
    {Object? arguments}
  ) {
    return Navigator.of(this).pushNamedAndRemoveUntil(
      routeName, 
      predicate,
      arguments: arguments,
    );
  }

  void pop<T extends Object?>([T? result]) {
    Navigator.of(this).pop(result);
  }

  bool canPop() {
    return Navigator.of(this).canPop();
  }
}