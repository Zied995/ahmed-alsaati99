// مقدم خدمة الإعدادات
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/index.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';

class SettingsProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  
  AppSettings _settings = AppSettings();
  bool _isLoading = false;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;
  ThemeMode get themeMode => _settings.themeMode;
  Locale get locale => _settings.locale;
  String get defaultCurrency => _settings.defaultCurrency;

  // تحميل الإعدادات
  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      // تحميل من SharedPreferences أولاً (للإعدادات السريعة)
      final themeIndex = await _prefs.getInt(AppConstants.keyThemeMode) ?? 0;
      final localeLang = await _prefs.getString('${AppConstants.keyLocale}_lang') ?? 'ar';
      final localeCountry = await _prefs.getString('${AppConstants.keyLocale}_country') ?? 'AE';
      final defaultCurrency = await _prefs.getString(AppConstants.keyDefaultCurrency) ?? AppConstants.currencyUSD;
      final backupEnabled = await _prefs.getBool(AppConstants.keyBackupEnabled) ?? false;
      final autoBackup = await _prefs.getBool(AppConstants.keyAutoBackup) ?? false;
      
      _settings = AppSettings(
        themeMode: ThemeMode.values[themeIndex],
        locale: Locale(localeLang, localeCountry),
        defaultCurrency: defaultCurrency,
        backupEnabled: backupEnabled,
        autoBackup: autoBackup,
      );
      
      // تحميل باقي الإعدادات من قاعدة البيانات
      final settingsMap = await _databaseService.getAllSettings();
      if (settingsMap.isNotEmpty) {
        _settings = AppSettings.fromMap(settingsMap);
      }
    } catch (e) {
      print('Error loading settings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // حفظ الإعدادات
  Future<void> saveSettings() async {
    try {
      // حفظ في SharedPreferences
      await _prefs.setInt(AppConstants.keyThemeMode, _settings.themeMode.index);
      await _prefs.setString('${AppConstants.keyLocale}_lang', _settings.locale.languageCode);
      await _prefs.setString('${AppConstants.keyLocale}_country', _settings.locale.countryCode ?? '');
      await _prefs.setString(AppConstants.keyDefaultCurrency, _settings.defaultCurrency);
      await _prefs.setBool(AppConstants.keyBackupEnabled, _settings.backupEnabled);
      await _prefs.setBool(AppConstants.keyAutoBackup, _settings.autoBackup);
      
      // حفظ في قاعدة البيانات
      final settingsMap = _settings.toMap();
      for (final entry in settingsMap.entries) {
        await _databaseService.saveSetting(entry.key, entry.value.toString());
      }
      
      notifyListeners();
    } catch (e) {
      print('Error saving settings: $e');
    }
  }

  // تعيين وضع الثيم
  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await saveSettings();
  }

  // تعيين اللغة
  Future<void> setLocale(Locale locale) async {
    _settings = _settings.copyWith(locale: locale);
    await saveSettings();
  }

  // تعيين العملة الافتراضية
  Future<void> setDefaultCurrency(String currency) async {
    _settings = _settings.copyWith(defaultCurrency: currency);
    await saveSettings();
  }

  // تفعيل/تعطيل النسخ الاحتياطي
  Future<void> setBackupEnabled(bool enabled) async {
    _settings = _settings.copyWith(backupEnabled: enabled);
    await saveSettings();
  }

  // تفعيل/تعطيل النسخ الاحتياطي التلقائي
  Future<void> setAutoBackup(bool enabled) async {
    _settings = _settings.copyWith(autoBackup: enabled);
    await saveSettings();
  }

  // تعيين فاصل النسخ الاحتياطي التلقائي
  Future<void> setAutoBackupInterval(int hours) async {
    _settings = _settings.copyWith(autoBackupInterval: hours);
    await saveSettings();
  }

  // حفظ توكن Google Drive
  Future<void> setGoogleDriveToken(String? token) async {
    _settings = _settings.copyWith(googleDriveToken: token);
    await saveSettings();
  }

  // تحديث تاريخ آخر نسخة احتياطية
  Future<void> updateLastBackupDate(DateTime date) async {
    _settings = _settings.copyWith(lastBackupDate: date);
    await saveSettings();
  }

  // إعدادات الإشعارات
  Future<void> setNotificationsEnabled(bool enabled) async {
    _settings = _settings.copyWith(notificationsEnabled: enabled);
    await saveSettings();
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _settings = _settings.copyWith(soundEnabled: enabled);
    await saveSettings();
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    _settings = _settings.copyWith(vibrationEnabled: enabled);
    await saveSettings();
  }

  // إظهار الأرقام العشرية للدينار العراقي
  Future<void> setShowDecimalsForIQD(bool show) async {
    _settings = _settings.copyWith(showDecimalsForIQD: show);
    await saveSettings();
  }

  // تعيين تنسيق التاريخ
  Future<void> setDateFormat(String format) async {
    _settings = _settings.copyWith(dateFormat: format);
    await saveSettings();
  }

  // تعيين تنسيق الوقت
  Future<void> setTimeFormat(String format) async {
    _settings = _settings.copyWith(timeFormat: format);
    await saveSettings();
  }

  // إعادة تعيين الإعدادات للافتراضي
  Future<void> resetToDefaults() async {
    _settings = AppSettings();
    await saveSettings();
  }
}