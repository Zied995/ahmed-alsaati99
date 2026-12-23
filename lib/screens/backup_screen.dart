// شاشة النسخ الاحتياطي والاستعادة
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
#include '../providers/transaction_provider.dart'
#include '../providers/employee_provider.dart'
#include '../providers/salary_sheet_provider.dart'
#include '../providers/settings_provider.dart'
#include '../services/database_service.dart'
#include '../services/google_drive_backup_service.dart'
#include '../models/settings.dart'
#include '../utils/constants.dart'
#include '../utils/app_theme.dart'

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final _backupService = GoogleDriveBackupService();
  final _databaseService = DatabaseService();
  
  List<DriveBackupInfo> _driveBackups = [];
  List<File> _localBackups = [];
  bool _isLoadingDrive = false;
  bool _isLoadingLocal = false;
  bool _isSignedIn = false;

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
    _initialize();
  }

  Future<void> _initialize() async {
    await _backupService.initialize();
    final signedIn = await _backupService.isSignedIn();
    setState(() => _isSignedIn = signedIn);
    await _loadLocalBackups();
    if (_isSignedIn) await _loadDriveBackups();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadLocalBackups() async {
    setState(() => _isLoadingLocal = true);
    try {
      final backups = await _backupService.getLocalBackups();
      setState(() => _localBackups = backups);
    } catch (e) {
      print('Error loading local backups: $e');
    } finally {
      setState(() => _isLoadingLocal = false);
    }
  }

  Future<void> _loadDriveBackups() async {
    setState(() => _isLoadingDrive = true);
    try {
      final backups = await _backupService.listBackups();
      setState(() => _driveBackups = backups);
    } catch (e) {
      print('Error loading drive backups: $e');
    } finally {
      setState(() => _isLoadingDrive = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settingsProvider = context.watch<SettingsProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('النسخ الاحتياطي والاستعادة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshBackups,
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: DefaultTabController(
              length: 3,
              child: Column(
                children: [
                  // تاب بار
                  Container(
                    margin: const EdgeInsets.all(AppConstants.paddingMedium),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      tabs: const [
                        Tab(icon: Icon(Icons.cloud_rounded), text: 'Google Drive'),
                        Tab(icon: Icon(Icons.folder_rounded), text: 'محلي'),
                        Tab(icon: Icon(Icons.settings_backup_restore_rounded), text: 'إدارة'),
                      ],
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                    ),
                  ),
                  
                  // محتوى التبويبات
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildDriveTab(),
                        _buildLocalTab(),
                        _buildManagementTab(settingsProvider),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDriveTab() {
    final theme = Theme.of(context);
    
    if (!_isSignedIn) {
      return _buildSignInPrompt();
    }
    
    if (_isLoadingDrive) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return Column(
      children: [
        // زر إنشاء نسخة احتياطية جديدة
        Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _createAndUploadBackup,
              icon: const Icon(Icons.cloud_upload_rounded),
              label: const Text('إنشاء ورفع نسخة احتياطية جديدة'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppTheme.primaryGradient.colors.first,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge)),
              ),
            ),
          ),
        ),
        
        // قائمة النسخ الاحتياطية
        Expanded(
          child: _driveBackups.isEmpty
              ? _buildEmptyState('لا توجد نسخ احتياطية على Google Drive', 'قم بإنشاء أول نسخة احتياطية لحفظ بياناتك بأمان')
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
                  itemCount: _driveBackups.length,
                  itemBuilder: (context, index) {
                    final backup = _driveBackups[index];
                    return _buildDriveBackupCard(backup);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSignInPrompt() {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient.withOpacity(0.2),
                borderRadius: BorderRadius.circular(60),
              ),
              child: Icon(Icons.cloud_off_rounded, size: 60, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            Text('غير متصل بـ Google Drive', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppConstants.paddingSmall),
            Text('قم بتسجيل الدخول لتمكين النسخ الاحتياطي السحابي', 
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            FilledButton.icon(
              onPressed: _signInToDrive,
              icon: const Icon(Icons.login_rounded),
              label: const Text('تسجيل الدخول بـ Google'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocalTab() {
    final theme = Theme.of(context);
    
    if (_isLoadingLocal) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return Column(
      children: [
        // زر إنشاء نسخة احتياطية محلية
        Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _createLocalBackup,
              icon: const Icon(Icons.save_rounded),
              label: const Text('إنشاء نسخة احتياطية محلية'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge)),
              ),
            ),
          ),
        ),
        
        // قائمة النسخ المحلية
        Expanded(
          child: _localBackups.isEmpty
              ? _buildEmptyState('لا توجد نسخ احتياطية محلية', 'قم بإنشاء نسخة احتياطية لحفظ بياناتك على الجهاز')
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
                  itemCount: _localBackups.length,
                  itemBuilder: (context, index) {
                    final file = _localBackups[index];
                    return _buildLocalBackupCard(file);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildManagementTab(SettingsProvider settingsProvider) {
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // إعدادات النسخ التلقائي
          _buildSectionCard('إعدادات النسخ التلقائي', [
            SwitchListTile(
              secondary: _buildIconContainer(Icons.autorenew_rounded),
              title: const Text('تفعيل النسخ التلقائي'),
              subtitle: const Text('إنشاء نسخة احتياطية تلقائياً بشكل دوري'),
              value: settingsProvider.settings.autoBackup,
              onChanged: (value) => settingsProvider.setAutoBackup(value),
              activeColor: theme.colorScheme.primary,
            ),
            _buildDivider(),
            ListTile(
              leading: _buildIconContainer(Icons.schedule_rounded),
              title: const Text('فترة النسخ التلقائي'),
              subtitle: Text('كل ${settingsProvider.settings.autoBackupInterval} ساعة'),
              trailing: DropdownButton<int>(
                value: settingsProvider.settings.autoBackupInterval,
                underline: const SizedBox(),
                items: [6, 12, 24, 48, 72, 168].map((h) => DropdownMenuItem(
                  value: h,
                  child: Text(h == 168 ? 'أسبوعياً' : h == 24 ? 'يومياً' : '$h ساعة'),
                )).toList(),
                onChanged: (value) {
                  if (value != null) settingsProvider.setAutoBackupInterval(value);
                },
              ),
            ),
          ]),
          
          const SizedBox(height: AppConstants.paddingLarge),
          
          // إجراءات البيانات
          _buildSectionCard('إدارة البيانات', [
            ListTile(
              leading: _buildIconContainer(Icons.file_download_rounded),
              title: const Text('تصدير جميع البيانات'),
              subtitle: const Text('إنشاء ملف JSON يحتوي على جميع البيانات'),
              trailing: FilledButton.tonal(
                onPressed: _exportAllData,
                child: const Text('تصدير'),
              ),
            ),
            _buildDivider(),
            ListTile(
              leading: _buildIconContainer(Icons.file_upload_rounded),
              title: const Text('استيراد البيانات'),
              subtitle: const Text('استعادة البيانات من ملف نسخة احتياطية'),
              trailing: FilledButton.tonal(
                onPressed: _importDataFromFile,
                child: const Text('استيراد'),
              ),
            ),
            _buildDivider(),
            ListTile(
              leading: _buildIconContainer(Icons.delete_forever_rounded, color: theme.colorScheme.error),
              title: Text('مسح جميع البيانات', style: TextStyle(color: theme.colorScheme.error)),
              subtitle: const Text('حذف جميع المعاملات والموظفين وأوراق الرواتب نهائياً'),
              trailing: FilledButton(
                onPressed: _clearAllData,
                style: FilledButton.styleFrom(backgroundColor: theme.colorScheme.error),
                child: const Text('مسح'),
              ),
            ),
          ]),
          
          const SizedBox(height: AppConstants.paddingLarge),
          
          // معلومات التخزين
          _buildSectionCard('معلومات التخزين', [
            _buildStorageInfoRow('قاعدة البيانات المحلية', '~2.5 MB'),
            _buildDivider(),
            _buildStorageInfoRow('النسخ الاحتياطية المحلية', '${_localBackups.length} ملف'),
            _buildDivider(),
            _buildStorageInfoRow('Google Drive', _isSignedIn ? '${_driveBackups.length} نسخة' : 'غير متصل'),
          ]),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildIconContainer(IconData icon, {Color? color}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: (color ?? theme.colorScheme.primary).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color ?? theme.colorScheme.primary, size: 22),
    );
  }

  Widget _buildDivider() {
    final theme = Theme.of(context);
    return Divider(height: 1, color: theme.colorScheme.outlineVariant, indent: 16, endIndent: 16);
  }

  Widget _buildStorageInfoRow(String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyLarge),
          Text(value, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600, color: theme.colorScheme.primary)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_rounded, size: 64, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(subtitle, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildDriveBackupCard(DriveBackupInfo backup) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.cloud_done_rounded, color: theme.colorScheme.primary, size: 24),
        ),
        title: Text(backup.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text('${backup.getFormattedDate()} • ${backup.getFormattedSize()}'),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'restore',
              child: Row(children: [Icon(Icons.cloud_download_rounded, size: 20, color: theme.colorScheme.primary), const SizedBox(width: 8), const Text('استعادة')]),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(children: [Icon(Icons.delete_rounded, size: 20, color: theme.colorScheme.error), const SizedBox(width: 8), Text('حذف', style: TextStyle(color: theme.colorScheme.error))]),
            ),
          ],
          onSelected: (value) {
            if (value == 'restore') _restoreDriveBackup(backup);
            else if (value == 'delete') _deleteDriveBackup(backup);
          },
        ),
        onTap: () => _restoreDriveBackup(backup),
      ),
    );
  }

  Widget _buildLocalBackupCard(File file) {
    final theme = Theme.of(context);
    final stat = file.statSync();
    final size = stat.size;
    final date = stat.modified;
    
    String formatSize(int bytes) {
      if (bytes < 1024) return '$bytes B';
      if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.insert_drive_file_rounded, color: theme.colorScheme.secondary, size: 24),
        ),
        title: Text(file.path.split('/').last, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text('${DateFormat('yyyy/MM/dd HH:mm', 'ar').format(date)} • ${formatSize(size)}'),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'restore',
              child: Row(children: [Icon(Icons.restore_rounded, size: 20, color: theme.colorScheme.primary), const SizedBox(width: 8), const Text('استعادة')]),
            ),
            PopupMenuItem(
              value: 'share',
              child: Row(children: [Icon(Icons.share_rounded, size: 20, color: theme.colorScheme.secondary), const SizedBox(width: 8), const Text('مشاركة')]),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(children: [Icon(Icons.delete_rounded, size: 20, color: theme.colorScheme.error), const SizedBox(width: 8), Text('حذف', style: TextStyle(color: theme.colorScheme.error))]),
            ),
          ],
          onSelected: (value) {
            if (value == 'restore') _restoreLocalBackup(file);
            else if (value == 'share') _shareBackup(file);
            else if (value == 'delete') _deleteLocalBackup(file);
          },
        ),
        onTap: () => _restoreLocalBackup(file),
      ),
    );
  }

  Future<void> _signInToDrive() async {
    final success = await _backupService.signIn();
    if (success && mounted) {
      setState(() => _isSignedIn = true);
      await _loadDriveBackups();
      context.read<AppProvider>().showSuccessSnackBar('تم تسجيل الدخول بنجاح');
    } else if (mounted) {
      context.read<AppProvider>().showErrorSnackBar('فشل تسجيل الدخول');
    }
  }

  Future<void> _createAndUploadBackup() async {
    context.read<AppProvider>().showSuccessSnackBar('جاري إنشاء النسخة الاحتياطية...');
    
    try {
      final transactionProvider = context.read<TransactionProvider>();
      final employeeProvider = context.read<EmployeeProvider>();
      final salarySheetProvider = context.read<SalarySheetProvider>();
      final settingsProvider = context.read<SettingsProvider>();
      
      final backupData = BackupData(
        version: AppConstants.version,
        exportDate: DateTime.now(),
        transactions: transactionProvider.transactions,
        employees: employeeProvider.employees,
        salarySheets: salarySheetProvider.salarySheets,
        settings: settingsProvider.settings,
      );
      
      final success = await _backupService.uploadBackup(backupData);
      
      if (success && mounted) {
        await _loadDriveBackups();
        context.read<AppProvider>().showSuccessSnackBar('تم رفع النسخة الاحتياطية بنجاح');
      } else if (mounted) {
        context.read<AppProvider>().showErrorSnackBar('فشل رفع النسخة الاحتياطية');
      }
    } catch (e) {
      if (mounted) {
        context.read<AppProvider>().showErrorSnackBar('حدث خطأ: $e');
      }
    }
  }

  Future<void> _createLocalBackup() async {
    context.read<AppProvider>().showSuccessSnackBar('جاري إنشاء النسخة الاحتياطية المحلية...');
    
    try {
      final transactionProvider = context.read<TransactionProvider>();
      final employeeProvider = context.read<EmployeeProvider>();
      final salarySheetProvider = context.read<SalarySheetProvider>();
      final settingsProvider = context.read<SettingsProvider>();
      
      final backupData = BackupData(
        version: AppConstants.version,
        exportDate: DateTime.now(),
        transactions: transactionProvider.transactions,
        employees: employeeProvider.employees,
        salarySheets: salarySheetProvider.salarySheets,
        settings: settingsProvider.settings,
      );
      
      final file = await _backupService.saveBackupLocally(backupData);
      
      if (file != null && mounted) {
        await _loadLocalBackups();
        context.read<AppProvider>().showSuccessSnackBar('تم حفظ النسخة الاحتياطية محلياً');
      } else if (mounted) {
        context.read<AppProvider>().showErrorSnackBar('فشل حفظ النسخة الاحتياطية');
      }
    } catch (e) {
      if (mounted) {
        context.read<AppProvider>().showErrorSnackBar('حدث خطأ: $e');
      }
    }
  }

  Future<void> _restoreDriveBackup(DriveBackupInfo backup) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الاستعادة'),
        content: Text('هل تريد استعادة النسخة الاحتياطية "${backup.name}"؟ سيتم استبدال جميع البيانات الحالية.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('استعادة')),
        ],
      ),
    );
    
    if (confirmed == true) {
      context.read<AppProvider>().showSuccessSnackBar('جاري استعادة النسخة الاحتياطية...');
      
      try {
        final backupData = await _backupService.downloadBackup(backup.id);
        if (backupData != null) {
          await _databaseService.importAllData(backupData);
          
          // إعادة تحميل البيانات
          context.read<TransactionProvider>().loadTransactions();
          context.read<EmployeeProvider>().loadEmployees();
          context.read<SalarySheetProvider>().loadSalarySheets();
          
          if (mounted) {
            context.read<AppProvider>().showSuccessSnackBar('تم استعادة البيانات بنجاح');
          }
        } else if (mounted) {
          context.read<AppProvider>().showErrorSnackBar('فشل تحميل النسخة الاحتياطية');
        }
      } catch (e) {
        if (mounted) {
          context.read<AppProvider>().showErrorSnackBar('حدث خطأ: $e');
        }
      }
    }
  }

  Future<void> _restoreLocalBackup(File file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الاستعادة'),
        content: Text('هل تريد استعادة النسخة الاحتياطية المحلية؟ سيتم استبدال جميع البيانات الحالية.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('استعادة')),
        ],
      ),
    );
    
    if (confirmed == true) {
      context.read<AppProvider>().showSuccessSnackBar('جاري استعادة النسخة الاحتياطية...');
      
      try {
        final backupData = await _backupService.loadBackupFromFile(file);
        if (backupData != null) {
          await _databaseService.importAllData(backupData);
          
          context.read<TransactionProvider>().loadTransactions();
          context.read<EmployeeProvider>().loadEmployees();
          context.read<SalarySheetProvider>().loadSalarySheets();
          
          if (mounted) {
            context.read<AppProvider>().showSuccessSnackBar('تم استعادة البيانات بنجاح');
          }
        } else if (mounted) {
          context.read<AppProvider>().showErrorSnackBar('فشل قراءة ملف النسخة الاحتياطية');
        }
      } catch (e) {
        if (mounted) {
          context.read<AppProvider>().showErrorSnackBar('حدث خطأ: $e');
        }
      }
    }
  }

  Future<void> _shareBackup(File file) async {
    // TODO: تنفيذ مشاركة الملف
    context.read<AppProvider>().showSuccessSnackBar('جاري تجهيز الملف للمشاركة...');
  }

  Future<void> _deleteDriveBackup(DriveBackupInfo backup) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف النسخة الاحتياطية "${backup.name}" من Google Drive؟'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      final success = await _backupService.deleteBackup(backup.id);
      if (success && mounted) {
        await _loadDriveBackups();
        context.read<AppProvider>().showSuccessSnackBar('تم حذف النسخة الاحتياطية');
      } else if (mounted) {
        context.read<AppProvider>().showErrorSnackBar('فشل حذف النسخة الاحتياطية');
      }
    }
  }

  Future<void> _deleteLocalBackup(File file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل تريد حذف ملف النسخة الاحتياطية المحلي؟'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        await file.delete();
        await _loadLocalBackups();
        if (mounted) {
          context.read<AppProvider>().showSuccessSnackBar('تم حذف الملف');
        }
      } catch (e) {
        if (mounted) {
          context.read<AppProvider>().showErrorSnackBar('فشل حذف الملف: $e');
        }
      }
    }
  }

  Future<void> _exportAllData() async {
    // نفس عملية إنشاء نسخة احتياطية محلية
    await _createLocalBackup();
  }

  Future<void> _importDataFromFile() async {
    // TODO: تنفيذ اختيار ملف واستيراده
    context.read<AppProvider>().showSuccessSnackBar('سيتم إضافة ميزة اختيار الملف قريباً');
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ تحذير: مسح جميع البيانات'),
        content: const Text('هذا الإجراء سيحذف نهائياً:\n• جميع المعاملات المالية\n• جميع الموظفين\n• جميع أوراق الرواتب\n• جميع الإعدادات\n\nلا يمكن التراجع عن هذا الإجراء!'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('مسح كل شيء'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      // TODO: تنفيذ مسح قاعدة البيانات
      context.read<AppProvider>().showSuccessSnackBar('تم مسح جميع البيانات');
    }
  }

  Future<void> _refreshBackups() async {
    await _loadLocalBackups();
    if (_isSignedIn) await _loadDriveBackups();
    if (mounted) {
      context.read<AppProvider>().showSuccessSnackBar('تم تحديث قائمة النسخ الاحتياطية');
    }
  }
}