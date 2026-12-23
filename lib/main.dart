// ملف التكوين الرئيسي للتطبيق
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'providers/app_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/currency_provider.dart';
import 'providers/employee_provider.dart';
import 'providers/salary_sheet_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/main_screen.dart';
import 'utils/app_theme.dart';
import 'utils/app_router.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تهيئة تنسيق التواريخ للعربية
  await initializeDateFormatting('ar', null);
  
  // تهيئة مقدمي الخدمة
  final appProvider = AppProvider();
  await appProvider.initialize();
  
  final settingsProvider = SettingsProvider();
  await settingsProvider.loadSettings();
  
  final currencyProvider = CurrencyProvider();
  await currencyProvider.loadCurrencies();
  
  final transactionProvider = TransactionProvider();
  await transactionProvider.loadTransactions();
  
  final employeeProvider = EmployeeProvider();
  await employeeProvider.loadEmployees();
  
  final salarySheetProvider = SalarySheetProvider();
  await salarySheetProvider.loadSalarySheets();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appProvider),
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: currencyProvider),
        ChangeNotifierProvider.value(value: transactionProvider),
        ChangeNotifierProvider.value(value: employeeProvider),
        ChangeNotifierProvider.value(value: salarySheetProvider),
      ],
      child: const AhmedAlsaatiAccountingApp(),
    ),
  );
}

class AhmedAlsaatiAccountingApp extends StatelessWidget {
  const AhmedAlsaatiAccountingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<SettingsProvider, AppProvider>(
      builder: (context, settingsProvider, appProvider, child) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settingsProvider.themeMode,
          locale: settingsProvider.locale,
          supportedLocales: const [
            Locale('ar', 'AE'),
            Locale('en', 'US'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          initialRoute: AppRouter.splashRoute,
          onGenerateRoute: AppRouter.generateRoute,
          navigatorKey: appProvider.navigatorKey,
        );
      },
    );
  }
}