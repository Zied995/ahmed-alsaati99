// نماذج البيانات - الإعدادات
import '../utils/constants.dart';

class AppSettings {
  final ThemeMode themeMode;
  final Locale locale;
  final String defaultCurrency;
  final bool backupEnabled;
  final bool autoBackup;
  final String? googleDriveToken;
  final DateTime? lastBackupDate;
  final bool notificationsEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final int autoBackupInterval; // بالساعات
  final String? backupFolderPath;
  final bool showDecimalsForIQD;
  final String dateFormat;
  final String timeFormat;

  AppSettings({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('ar', 'AE'),
    this.defaultCurrency = AppConstants.currencyUSD,
    this.backupEnabled = false,
    this.autoBackup = false,
    this.googleDriveToken,
    this.lastBackupDate,
    this.notificationsEnabled = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.autoBackupInterval = 24,
    this.backupFolderPath,
    this.showDecimalsForIQD = false,
    this.dateFormat = 'yyyy/MM/dd',
    this.timeFormat = 'HH:mm',
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    String? defaultCurrency,
    bool? backupEnabled,
    bool? autoBackup,
    String? googleDriveToken,
    DateTime? lastBackupDate,
    bool? notificationsEnabled,
    bool? soundEnabled,
    bool? vibrationEnabled,
    int? autoBackupInterval,
    String? backupFolderPath,
    bool? showDecimalsForIQD,
    String? dateFormat,
    String? timeFormat,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      backupEnabled: backupEnabled ?? this.backupEnabled,
      autoBackup: autoBackup ?? this.autoBackup,
      googleDriveToken: googleDriveToken ?? this.googleDriveToken,
      lastBackupDate: lastBackupDate ?? this.lastBackupDate,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      autoBackupInterval: autoBackupInterval ?? this.autoBackupInterval,
      backupFolderPath: backupFolderPath ?? this.backupFolderPath,
      showDecimalsForIQD: showDecimalsForIQD ?? this.showDecimalsForIQD,
      dateFormat: dateFormat ?? this.dateFormat,
      timeFormat: timeFormat ?? this.timeFormat,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'themeMode': themeMode.index,
      'localeLanguage': locale.languageCode,
      'localeCountry': locale.countryCode,
      'defaultCurrency': defaultCurrency,
      'backupEnabled': backupEnabled ? 1 : 0,
      'autoBackup': autoBackup ? 1 : 0,
      'googleDriveToken': googleDriveToken,
      'lastBackupDate': lastBackupDate?.millisecondsSinceEpoch,
      'notificationsEnabled': notificationsEnabled ? 1 : 0,
      'soundEnabled': soundEnabled ? 1 : 0,
      'vibrationEnabled': vibrationEnabled ? 1 : 0,
      'autoBackupInterval': autoBackupInterval,
      'backupFolderPath': backupFolderPath,
      'showDecimalsForIQD': showDecimalsForIQD ? 1 : 0,
      'dateFormat': dateFormat,
      'timeFormat': timeFormat,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      themeMode: ThemeMode.values[map['themeMode'] as int? ?? 0],
      locale: Locale(
        map['localeLanguage'] as String? ?? 'ar',
        map['localeCountry'] as String? ?? 'AE',
      ),
      defaultCurrency: map['defaultCurrency'] as String? ?? AppConstants.currencyUSD,
      backupEnabled: (map['backupEnabled'] as int? ?? 0) == 1,
      autoBackup: (map['autoBackup'] as int? ?? 0) == 1,
      googleDriveToken: map['googleDriveToken'] as String?,
      lastBackupDate: map['lastBackupDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastBackupDate'] as int)
          : null,
      notificationsEnabled: (map['notificationsEnabled'] as int? ?? 1) == 1,
      soundEnabled: (map['soundEnabled'] as int? ?? 1) == 1,
      vibrationEnabled: (map['vibrationEnabled'] as int? ?? 1) == 1,
      autoBackupInterval: map['autoBackupInterval'] as int? ?? 24,
      backupFolderPath: map['backupFolderPath'] as String?,
      showDecimalsForIQD: (map['showDecimalsForIQD'] as int? ?? 0) == 1,
      dateFormat: map['dateFormat'] as String? ?? 'yyyy/MM/dd',
      timeFormat: map['timeFormat'] as String? ?? 'HH:mm',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.index,
      'locale': '${locale.languageCode}_${locale.countryCode}',
      'defaultCurrency': defaultCurrency,
      'backupEnabled': backupEnabled,
      'autoBackup': autoBackup,
      'googleDriveToken': googleDriveToken,
      'lastBackupDate': lastBackupDate?.toIso8601String(),
      'notificationsEnabled': notificationsEnabled,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
      'autoBackupInterval': autoBackupInterval,
      'backupFolderPath': backupFolderPath,
      'showDecimalsForIQD': showDecimalsForIQD,
      'dateFormat': dateFormat,
      'timeFormat': timeFormat,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final localeParts = (json['locale'] as String? ?? 'ar_AE').split('_');
    return AppSettings(
      themeMode: ThemeMode.values[json['themeMode'] as int? ?? 0],
      locale: Locale(localeParts[0], localeParts.length > 1 ? localeParts[1] : 'AE'),
      defaultCurrency: json['defaultCurrency'] as String? ?? AppConstants.currencyUSD,
      backupEnabled: json['backupEnabled'] as bool? ?? false,
      autoBackup: json['autoBackup'] as bool? ?? false,
      googleDriveToken: json['googleDriveToken'] as String?,
      lastBackupDate: json['lastBackupDate'] != null
          ? DateTime.parse(json['lastBackupDate'] as String)
          : null,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      autoBackupInterval: json['autoBackupInterval'] as int? ?? 24,
      backupFolderPath: json['backupFolderPath'] as String?,
      showDecimalsForIQD: json['showDecimalsForIQD'] as bool? ?? false,
      dateFormat: json['dateFormat'] as String? ?? 'yyyy/MM/dd',
      timeFormat: json['timeFormat'] as String? ?? 'HH:mm',
    );
  }

  String getThemeModeLabel(String locale) {
    switch (themeMode) {
      case ThemeMode.light:
        return locale == 'ar' ? 'فاتح' : 'Light';
      case ThemeMode.dark:
        return locale == 'ar' ? 'داكن' : 'Dark';
      case ThemeMode.system:
        return locale == 'ar' ? 'النظام' : 'System';
    }
  }

  String getLocaleLabel(String locale) {
    if (locale == 'ar') {
      switch (this.locale.languageCode) {
        case 'ar':
          return 'العربية';
        case 'en':
          return 'English';
        default:
          return this.locale.languageCode;
      }
    }
    return this.locale.languageCode;
  }
}

// نموذج بيانات النسخ الاحتياطي
class BackupData {
  final String version;
  final DateTime exportDate;
  final List<Transaction> transactions;
  final List<Employee> employees;
  final List<SalarySheet> salarySheets;
  final AppSettings settings;
  final int transactionCount;
  final int employeeCount;
  final int salarySheetCount;

  BackupData({
    required this.version,
    required this.exportDate,
    required this.transactions,
    required this.employees,
    required this.salarySheets,
    required this.settings,
  }) : transactionCount = transactions.length,
       employeeCount = employees.length,
       salarySheetCount = salarySheets.length;

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'exportDate': exportDate.toIso8601String(),
      'transactions': transactions.map((e) => e.toJson()).toList(),
      'employees': employees.map((e) => e.toJson()).toList(),
      'salarySheets': salarySheets.map((e) => e.toJson()).toList(),
      'settings': settings.toJson(),
      'transactionCount': transactionCount,
      'employeeCount': employeeCount,
      'salarySheetCount': salarySheetCount,
    };
  }

  factory BackupData.fromJson(Map<String, dynamic> json) {
    return BackupData(
      version: json['version'] as String,
      exportDate: DateTime.parse(json['exportDate'] as String),
      transactions: (json['transactions'] as List<dynamic>)
          .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
          .toList(),
      employees: (json['employees'] as List<dynamic>)
          .map((e) => Employee.fromJson(e as Map<String, dynamic>))
          .toList(),
      salarySheets: (json['salarySheets'] as List<dynamic>)
          .map((e) => SalarySheet.fromJson(e as Map<String, dynamic>))
          .toList(),
      settings: AppSettings.fromJson(json['settings'] as Map<String, dynamic>),
    );
  }

  String getFormattedExportDate({String locale = 'ar'}) {
    final formatter = DateFormat('yyyy/MM/dd HH:mm', locale);
    return formatter.format(exportDate);
  }
}