// شاشة الإعدادات
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/settings_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/employee_provider.dart'
#include '../services/google_drive_backup_service.dart'
#include '../utils/constants.dart'
#include '../utils/app_theme.dart'

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final _backupService = GoogleDriveBackupService();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
    _checkBackupStatus();
  }

  Future<void> _checkBackupStatus() async {
    await _backupService.initialize();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              children: [
                // قسم المظهر
                _buildSectionHeader('المظهر', Icons.palette_rounded),
                _buildSettingsCard([
                  _buildThemeSelector(settings, settingsProvider),
                  _buildDivider(),
                  _buildLanguageSelector(settings, settingsProvider),
                ]),
                
                const SizedBox(height: AppConstants.paddingLarge),
                
                // قسم العملة
                _buildSectionHeader('العملة', Icons.currency_exchange_rounded),
                _buildSettingsCard([
                  _buildDefaultCurrencySelector(settings, settingsProvider),
                  _buildDivider(),
                  _buildShowDecimalsToggle(settings, settingsProvider),
                ]),
                
                const SizedBox(height: AppConstants.paddingLarge),
                
                // قسم النسخ الاحتياطي
                _buildSectionHeader('النسخ الاحتياطي', Icons.backup_rounded),
                _buildSettingsCard([
                  _buildBackupToggle(settings, settingsProvider),
                  _buildDivider(),
                  _buildAutoBackupToggle(settings, settingsProvider),
                  _buildDivider(),
                  _buildAutoBackupInterval(settings, settingsProvider),
                  _buildDivider(),
                  _buildGoogleDriveSection(settingsProvider),
                ]),
                
                const SizedBox(height: AppConstants.paddingLarge),
                
                // قسم الإشعارات
                _buildSectionHeader('الإشعارات', Icons.notifications_rounded),
                _buildSettingsCard([
                  _buildNotificationToggles(settings, settingsProvider),
                ]),
                
                const SizedBox(height: AppConstants.paddingLarge),
                
                // قسم البيانات
                _buildSectionHeader('البيانات', Icons.storage_rounded),
                _buildSettingsCard([
                  _buildDataManagementButtons(settingsProvider),
                ]),
                
                const SizedBox(height: AppConstants.paddingLarge),
                
                // قسم حول التطبيق
                _buildSectionHeader('حول التطبيق', Icons.info_rounded),
                _buildSettingsCard([
                  _buildAboutSection(),
                ]),
                
                const SizedBox(height: AppConstants.paddingXLarge),
                
                // حقوق الملكية
                _buildRightsFooter(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.paddingSmall, left: AppConstants.paddingSmall),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: AppConstants.paddingSmall),
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge)),
      child: Column(children: children),
    );
  }

  Widget _buildDivider() {
    final theme = Theme.of(context);
    return Divider(height: 1, color: theme.colorScheme.outlineVariant, indent: 16, endIndent: 16);
  }

  Widget _buildThemeSelector(AppSettings settings, SettingsProvider provider) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.brightness_6_rounded, color: theme.colorScheme.primary, size: 22),
      ),
      title: Text('وضع المظهر', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(_getThemeModeLabel(settings.themeMode), style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      trailing: DropdownButton<ThemeMode>(
        value: settings.themeMode,
        underline: const SizedBox(),
        items: [
          DropdownMenuItem(value: ThemeMode.light, child: Text('فاتح', style: theme.textTheme.bodyLarge)),
          DropdownMenuItem(value: ThemeMode.dark, child: Text('داكن', style: theme.textTheme.bodyLarge)),
          DropdownMenuItem(value: ThemeMode.system, child: Text('النظام', style: theme.textTheme.bodyLarge)),
        ],
        onChanged: (value) {
          if (value != null) provider.setThemeMode(value);
        },
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light: return 'فاتح';
      case ThemeMode.dark: return 'داكن';
      case ThemeMode.system: return 'النظام';
    }
  }

  Widget _buildLanguageSelector(AppSettings settings, SettingsProvider provider) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.language_rounded, color: theme.colorScheme.primary, size: 22),
      ),
      title: Text('اللغة', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(settings.locale.languageCode == 'ar' ? 'العربية' : 'English', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      trailing: DropdownButton<Locale>(
        value: settings.locale,
        underline: const SizedBox(),
        items: [
          DropdownMenuItem(value: const Locale('ar', 'AE'), child: Text('العربية', style: theme.textTheme.bodyLarge)),
          DropdownMenuItem(value: const Locale('en', 'US'), child: Text('English', style: theme.textTheme.bodyLarge)),
        ],
        onChanged: (value) {
          if (value != null) provider.setLocale(value);
        },
      ),
    );
  }

  Widget _buildDefaultCurrencySelector(AppSettings settings, SettingsProvider provider) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.monetization_on_rounded, color: theme.colorScheme.primary, size: 22),
      ),
      title: Text('العملة الافتراضية', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(settings.defaultCurrency == AppConstants.currencyUSD ? 'دولار أمريكي (\$)' : 'دينار عراقي (د.ع)', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      trailing: DropdownButton<String>(
        value: settings.defaultCurrency,
        underline: const SizedBox(),
        items: [
          DropdownMenuItem(value: AppConstants.currencyUSD, child: Text('دولار أمريكي (\$)', style: theme.textTheme.bodyLarge)),
          DropdownMenuItem(value: AppConstants.currencyIQD, child: Text('دينار عراقي (د.ع)', style: theme.textTheme.bodyLarge)),
        ],
        onChanged: (value) {
          if (value != null) provider.setDefaultCurrency(value);
        },
      ),
    );
  }

  Widget _buildShowDecimalsToggle(AppSettings settings, SettingsProvider provider) {
    final theme = Theme.of(context);
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.format_list_numbered_rounded, color: theme.colorScheme.primary, size: 22),
      ),
      title: Text('إظهار الأرقام العشرية للدينار العراقي', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text('عرض كسور الدينار (مثل 1,000.500 د.ع)', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      value: settings.showDecimalsForIQD,
      onChanged: (value) => provider.setShowDecimalsForIQD(value),
      activeColor: theme.colorScheme.primary,
    );
  }

  Widget _buildBackupToggle(AppSettings settings, SettingsProvider provider) {
    final theme = Theme.of(context);
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.cloud_sync_rounded, color: theme.colorScheme.primary, size: 22),
      ),
      title: Text('تفعيل النسخ الاحتياطي', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text('السماح بحفظ النسخ الاحتياطية', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      value: settings.backupEnabled,
      onChanged: (value) => provider.setBackupEnabled(value),
      activeColor: theme.colorScheme.primary,
    );
  }

  Widget _buildAutoBackupToggle(AppSettings settings, SettingsProvider provider) {
    final theme = Theme.of(context);
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.autorenew_rounded, color: theme.colorScheme.primary, size: 22),
      ),
      title: Text('النسخ الاحتياطي التلقائي', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text('إنشاء نسخة احتياطية تلقائياً', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      value: settings.autoBackup,
      onChanged: (value) => provider.setAutoBackup(value),
      activeColor: theme.colorScheme.primary,
    );
  }

  Widget _buildAutoBackupInterval(AppSettings settings, SettingsProvider provider) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.schedule_rounded, color: theme.colorScheme.primary, size: 22),
      ),
      title: Text('فترة النسخ التلقائي', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text('كل ${settings.autoBackupInterval} ساعة', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      trailing: DropdownButton<int>(
        value: settings.autoBackupInterval,
        underline: const SizedBox(),
        items: [6, 12, 24, 48, 72, 168].map((hours) => DropdownMenuItem(
          value: hours,
          child: Text(hours == 168 ? 'أسبوعياً' : hours == 24 ? 'يومياً' : '$hours ساعة', style: theme.textTheme.bodyLarge),
        )).toList(),
        onChanged: (value) {
          if (value != null) provider.setAutoBackupInterval(value);
        },
      ),
    );
  }

  Widget _buildGoogleDriveSection(SettingsProvider provider) {
    final theme = Theme.of(context);
    return FutureBuilder<bool>(
      future: _backupService.isSignedIn(),
      builder: (context, snapshot) {
        final isSignedIn = snapshot.data ?? false;
        return Column(
          children: [
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSignedIn ? Colors.green.withOpacity(0.1) : theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.drive_file_move_rounded, color: isSignedIn ? Colors.green : theme.colorScheme.primary, size: 22),
              ),
              title: Text('Google Drive', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text(isSignedIn ? 'متصل - جاهز للنسخ الاحتياطي' : 'غير متصل', style: theme.textTheme.bodyMedium?.copyWith(color: isSignedIn ? Colors.green : theme.colorScheme.onSurfaceVariant)),
              trailing: FilledButton.tonal(
                onPressed: () async {
                  if (isSignedIn) {
                    await _backupService.signOut();
                    await provider.setGoogleDriveToken(null);
                  } else {
                    final success = await _backupService.signIn();
                    if (success) {
                      // الحصول على التوكن وحفظه
                    }
                  }
                  setState(() {});
                },
                child: Text(isSignedIn ? 'قطع الاتصال' : 'تسجيل الدخول'),
              ),
            ),
            if (isSignedIn) ...[
              _buildDivider(),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.cloud_upload_rounded, color: theme.colorScheme.primary, size: 22),
                ),
                title: Text('إنشاء نسخة احتياطية الآن', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                subtitle: Text('رفع البيانات الحالية إلى Google Drive', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                trailing: FilledButton(
                  onPressed: _createAndUploadBackup,
                  child: const Text('رفع'),
                ),
              ),
              _buildDivider(),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.cloud_download_rounded, color: theme.colorScheme.primary, size: 22),
                ),
                title: Text('استعادة من Google Drive', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                subtitle: Text('تحميل أحدث نسخة احتياطية', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                trailing: FilledButton.tonal(
                  onPressed: _restoreFromGoogleDrive,
                  child: const Text('استعادة'),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildNotificationToggles(AppSettings settings, SettingsProvider provider) {
    final theme = Theme.of(context);
    return Column(
      children: [
        SwitchListTile(
          secondary: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.notifications_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          title: Text('الإشعارات', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('استقبال إشعارات التطبيق', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          value: settings.notificationsEnabled,
          onChanged: (value) => provider.setNotificationsEnabled(value),
          activeColor: theme.colorScheme.primary,
        ),
        _buildDivider(),
        SwitchListTile(
          secondary: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.volume_up_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          title: Text('الأصوات', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('تشغيل أصوات الإشعارات', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          value: settings.soundEnabled,
          onChanged: (value) => provider.setSoundEnabled(value),
          activeColor: theme.colorScheme.primary,
        ),
        _buildDivider(),
        SwitchListTile(
          secondary: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.vibration_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          title: Text('الاهتزاز', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('اهتزاز الجهاز عند الإشعارات', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          value: settings.vibrationEnabled,
          onChanged: (value) => provider.setVibrationEnabled(value),
          activeColor: theme.colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildDataManagementButtons(SettingsProvider provider) {
    final theme = Theme.of(context);
    return Column(
      children: [
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.file_download_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          title: Text('تصدير البيانات', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('حفظ نسخة احتياطية محلياً', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          trailing: FilledButton.tonal(
            onPressed: _exportDataLocally,
            child: const Text('تصدير'),
          ),
        ),
        _buildDivider(),
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.file_upload_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          title: Text('استيراد البيانات', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text('استعادة من ملف نسخة احتياطية', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          trailing: FilledButton.tonal(
            onPressed: _importDataFromFile,
            child: const Text('استيراد'),
          ),
        ),
        _buildDivider(),
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.delete_forever_rounded, color: theme.colorScheme.error, size: 22),
          ),
          title: Text('مسح جميع البيانات', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: theme.colorScheme.error)),
          subtitle: Text('حذف جميع المعاملات والموظفين وأوراق الرواتب', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          trailing: FilledButton(
            onPressed: _clearAllData,
            style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
            child: const Text('مسح'),
          ),
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    final theme = Theme.of(context);
    return Column(
      children: [
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 28),
          ),
          title: Text(AppConstants.appNameShort, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          subtitle: Text('الإصدار ${AppConstants.version}', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
        _buildDivider(),
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.person_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          title: Text('المطور', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text(AppConstants.developerName, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
        _buildDivider(),
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.copyright_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          title: Text('الحقوق', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          subtitle: Text(AppConstants.rightsReserved, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ),
        _buildDivider(),
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.privacy_tip_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          title: Text('سياسة الخصوصية', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          trailing: const Icon(Icons.chevron_left_rounded),
          onTap: () => _launchUrl('https://example.com/privacy'),
        ),
        _buildDivider(),
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.description_rounded, color: theme.colorScheme.primary, size: 22),
          ),
          title: Text('شروط الاستخدام', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          trailing: const Icon(Icons.chevron_left_rounded),
          onTap: () => _launchUrl('https://example.com/terms'),
        ),
      ],
    );
  }

  Widget _buildRightsFooter() {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingLarge),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
      ),
      child: Column(
        children: [
          const Icon(Icons.gavel_rounded, color: Colors.white, size: 32),
          const SizedBox(height: AppConstants.paddingMedium),
          Text(
            AppConstants.rightsReserved,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.paddingSmall),
          Text(
            'تطبيق محاسبة شامل ومتكامل\nإدارة مالية ذكية بأسلوب عصري',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _createAndUploadBackup() async {
    // TODO: تنفيذ إنشاء ورفع النسخة الاحتياطية
    context.read<AppProvider>().showSuccessSnackBar('جاري إنشاء النسخة الاحتياطية...');
  }

  Future<void> _restoreFromGoogleDrive() async {
    // TODO: تنفيذ الاستعادة من Google Drive
    context.read<AppProvider>().showSuccessSnackBar('جاري الاستعادة من Google Drive...');
  }

  Future<void> _exportDataLocally() async {
    // TODO: تنفيذ التصدير المحلي
    context.read<AppProvider>().showSuccessSnackBar('تم تصدير البيانات بنجاح');
  }

  Future<void> _importDataFromFile() async {
    // TODO: تنفيذ الاستيراد من ملف
    context.read<AppProvider>().showSuccessSnackBar('جاري استيراد البيانات...');
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد مسح البيانات'),
        content: const Text('هل أنت متأكد من مسح جميع البيانات؟ هذا الإجراء لا يمكن التراجع عنه.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('مسح הכל'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      // TODO: تنفيذ مسح البيانات
      context.read<AppProvider>().showSuccessSnackBar('تم مسح جميع البيانات');
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}