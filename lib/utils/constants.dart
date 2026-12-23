// الثوابت العامة للتطبيق
class AppConstants {
  // معلومات التطبيق
  static const String appName = 'أحمد الساعاتي - محاسبة';
  static const String appNameShort = 'أحمد الساعاتي';
  static const String developerName = 'زيد أياد';
  static const String rightsReserved = 'جميع الحقوق محفوظة لـ زيد أياد';
  static const String version = '1.0.0';
  
  // العملات المدعومة
  static const String currencyUSD = 'USD';
  static const String currencyIQD = 'IQD';
  static const List<String> supportedCurrencies = [currencyUSD, currencyIQD];
  
  // رموز العملات
  static const Map<String, String> currencySymbols = {
    currencyUSD: '\$',
    currencyIQD: 'د.ع',
  };
  
  static const Map<String, String> currencyNames = {
    currencyUSD: 'الدولار الأمريكي',
    currencyIQD: 'الدينار العراقي',
  };
  
  static const Map<String, int> currencyDecimals = {
    currencyUSD: 2,
    currencyIQD: 0,
  };
  
  // أنواع المعاملات
  static const String transactionTypeIncome = 'income';   // داخل
  static const String transactionTypeExpense = 'expense'; // خارج
  static const String transactionTypeSalary = 'salary';   // رواتب
  
  // مفاتيح التخزين
  static const String keyFirstRun = 'first_run';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLocale = 'locale';
  static const String keyDefaultCurrency = 'default_currency';
  static const String keyBackupEnabled = 'backup_enabled';
  static const String keyAutoBackup = 'auto_backup';
  static const String keyGoogleDriveToken = 'google_drive_token';
  static const String keyLastBackupDate = 'last_backup_date';
  
  // قاعدة البيانات
  static const String databaseName = 'ahmed_alsaati_accounting.db';
  static const int databaseVersion = 1;
  static const String tableTransactions = 'transactions';
  static const String tableSettings = 'settings';
  static const String tableSalarySheets = 'salary_sheets';
  static const String tableEmployees = 'employees';
  
  // Google Drive
  static const String googleDriveFolderName = 'AhmedAlsaatiAccounting_Backups';
  static const List<String> googleDriveScopes = [
    'https://www.googleapis.com/auth/drive.file',
    'https://www.googleapis.com/auth/drive.appdata',
  ];
  
  // المسارات
  static const String splashRoute = '/';
  static const String mainRoute = '/main';
  static const String addTransactionRoute = '/add-transaction';
  static const String transactionDetailRoute = '/transaction-detail';
  static const String reportsRoute = '/reports';
  static const String salarySheetRoute = '/salary-sheet';
  static const String settingsRoute = '/settings';
  static const String backupRoute = '/backup';
  static const String employeesRoute = '/employees';
  
  // ألوان التطبيق
  static const int primaryColorValue = 0xFF1E3A8A;      // أزرق داكن
  static const int secondaryColorValue = 0xFF3B82F6;    // أزرق متوسط
  static const int accentColorValue = 0xFF10B981;       // أخضر
  static const int warningColorValue = 0xFFF59E0B;      // برتقالي
  static const int errorColorValue = 0xFFEF4444;        // أحمر
  static const int backgroundColorValue = 0xFFF8FAFC;   // رمادي فاتح جداً
  static const int surfaceColorValue = 0xFFFFFFFF;      // أبيض
  static const int textPrimaryValue = 0xFF1E293B;       // رمادي داكن جداً
  static const int textSecondaryValue = 0xFF64748B;     // رمادي متوسط
  
  // أبعاد
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 24.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  
  // رسوم متحركة
  static const Duration animationDurationShort = Duration(milliseconds: 200);
  static const Duration animationDurationMedium = Duration(milliseconds: 300);
  static const Duration animationDurationLong = Duration(milliseconds: 500);
}