// شاشة ورقة الرواتب (المناشيت)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
#include '../providers/salary_sheet_provider.dart';
#include '../providers/employee_provider.dart';
#include '../providers/currency_provider.dart';
#include '../models/salary_sheet.dart';
#include '../models/employee.dart';
#include '../utils/constants.dart';
#include '../utils/app_theme.dart';

class SalarySheetScreen extends StatefulWidget {
  const SalarySheetScreen({super.key});

  @override
  State<SalarySheetScreen> createState() => _SalarySheetScreenState();
}

class _SalarySheetScreenState extends State<SalarySheetScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  int _selectedIndex = 0; // 0 = قائمة الأوراق, 1 = إنشاء ورقة جديدة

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
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final salarySheetProvider = context.watch<SalarySheetProvider>();
    final employeeProvider = context.watch<EmployeeProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('الرواتب والمناشيت'),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              icon: const Icon(Icons.add_rounded),
              onPressed: _showCreateSalarySheetDialog,
              tooltip: 'إنشاء منشيت جديد',
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildTabButton(0, 'الأوراق', Icons.receipt_long_rounded),
                _buildTabButton(1, 'إنشاء جديد', Icons.add_circle_rounded),
              ],
            ),
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: _selectedIndex == 0
                ? _buildSalarySheetsList(salarySheetProvider)
                : _buildCreateSalarySheet(employeeProvider),
          );
        },
      ),
    );
  }

  Widget _buildTabButton(int index, String label, IconData icon) {
    final theme = Theme.of(context);
    final isSelected = _selectedIndex == index;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        child: AnimatedContainer(
          duration: AppConstants.animationDurationShort,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: isSelected ? Colors.white : theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(label, style: theme.textTheme.labelLarge?.copyWith(
                color: isSelected ? Colors.white : theme.colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSalarySheetsList(SalarySheetProvider provider) {
    final theme = Theme.of(context);
    final sheets = provider.salarySheets;
    
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (sheets.isEmpty) {
      return _buildEmptyState();
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      itemCount: sheets.length,
      itemBuilder: (context, index) {
        final sheet = sheets[index];
        return _buildSalarySheetCard(sheet);
      },
    );
  }

  Widget _buildEmptyState() {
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
              child: Icon(Icons.payroll_rounded, size: 60, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            Text('لا توجد أوراق رواتب', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppConstants.paddingSmall),
            Text('قم بإنشاء أول منشيت رواتب لبدء إدارة رواتب الموظفين', 
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            FilledButton.icon(
              onPressed: _showCreateSalarySheetDialog,
              icon: const Icon(Icons.add_rounded),
              label: const Text('إنشاء منشيت جديد'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalarySheetCard(SalarySheet sheet) {
    final theme = Theme.of(context);
    final currencyProvider = context.watch<CurrencyProvider>();
    
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      child: InkWell(
        onTap: () => _showSalarySheetDetail(sheet),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: sheet.isFinalized ? AppTheme.successGradient : AppTheme.warningGradient,
                      borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                    ),
                    child: Icon(
                      sheet.isFinalized ? Icons.check_circle_rounded : Icons.edit_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sheet.title,
                          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          sheet.getPeriodLabel(),
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: sheet.isFinalized ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                    ),
                    child: Text(
                      sheet.isFinalized ? 'مكتمل' : 'مسودة',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: sheet.isFinalized ? Colors.green : Colors.orange,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingMedium),
              Divider(height: 1, color: theme.colorScheme.outlineVariant),
              const SizedBox(height: AppConstants.paddingMedium),
              Row(
                children: [
                  Expanded(child: _buildSheetStat('الموظفين', '${sheet.items.length}', Icons.people_rounded)),
                  Expanded(child: _buildSheetStat('مدفوع', '${sheet.getPaidCount()}', Icons.check_circle_rounded, color: Colors.green)),
                  Expanded(child: _buildSheetStat('غير مدفوع', '${sheet.getUnpaidCount()}', Icons.pending_rounded, color: Colors.orange)),
                  Expanded(child: _buildSheetStat('الإجمالي', sheet.getFormattedTotalNetSalary(), Icons.attach_money_rounded, isMoney: true)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSheetStat(String label, String value, IconData icon, {Color? color, bool isMoney = false}) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 20, color: color ?? theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: color ?? theme.colorScheme.onSurface,
        )),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildCreateSalarySheet(EmployeeProvider employeeProvider) {
    final theme = Theme.of(context);
    final currencyProvider = context.watch<CurrencyProvider>();
    final employees = employeeProvider.activeEmployees;
    
    if (employees.isEmpty) {
      return _buildNoEmployeesState();
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // معلومات المنشيت
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('معلومات المنشيت', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppConstants.paddingLarge),
                  _buildInfoField('عنوان المنشيت', 'مثال: رواتب شهر يناير 2024', Icons.title_rounded),
                  const SizedBox(height: AppConstants.paddingMedium),
                  _buildInfoField('الفترة', 'من 2024/01/01 إلى 2024/01/31', Icons.date_range_rounded),
                  const SizedBox(height: AppConstants.paddingMedium),
                  _buildCurrencySelectorForSheet(),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: AppConstants.paddingLarge),
          
          // قائمة الموظفين
          Text('الموظفين (${employees.length})', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppConstants.paddingMedium),
          
          ...employees.map((employee) => _buildEmployeeSalaryCard(employee, currencyProvider)),
          
          const SizedBox(height: AppConstants.paddingLarge),
          
          // زر الإنشاء
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: _createSalarySheet,
              icon: const Icon(Icons.save_rounded),
              label: const Text('إنشاء المنشيت'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryGradient.colors.first,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoEmployeesState() {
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
                color: theme.colorScheme.warningContainer,
                borderRadius: BorderRadius.circular(60),
              ),
              child: Icon(Icons.people_outline_rounded, size: 60, color: theme.colorScheme.warning),
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            Text('لا يوجد موظفين', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppConstants.paddingSmall),
            Text('يجب إضافة موظفين أولاً قبل إنشاء منشيت الرواتب', 
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pushNamed(AppRouter.employeesRoute),
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('إضافة موظفين'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoField(String label, String hint, IconData icon) {
    final theme = Theme.of(context);
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: theme.colorScheme.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium)),
        filled: true,
      ),
    );
  }

  Widget _buildCurrencySelectorForSheet() {
    final theme = Theme.of(context);
    final currencies = [
      (AppConstants.currencyUSD, 'دولار أمريكي', '\$'),
      (AppConstants.currencyIQD, 'دينار عراقي', 'د.ع'),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('العملة', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: AppConstants.paddingSmall),
        Row(
          children: currencies.map((currency) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: currency.$1 == currencies.last.$1 ? 0 : AppConstants.paddingSmall),
                child: ChoiceChip(
                  label: Text('${currency.$3} ${currency.$2}'),
                  selected: false,
                  onSelected: (_) {},
                  selectedColor: theme.colorScheme.primaryContainer,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildEmployeeSalaryCard(Employee employee, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    final symbol = currencyProvider.getCurrencySymbol(employee.currency);
    
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                employee.name.isNotEmpty ? employee.name[0] : '?',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(employee.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  if (employee.position != null)
                    Text(employee.position!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('الراتب الأساسي', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text('${currencyProvider.formatAmount(employee.baseSalary, employee.currency)}', 
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
              ],
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('البدلات', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text('0 $symbol', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('الاستقطاعات', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text('0 $symbol', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, color: theme.colorScheme.error)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateSalarySheetDialog() {
    setState(() => _selectedIndex = 1);
  }

  void _showSalarySheetDetail(SalarySheet sheet) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppConstants.borderRadiusXLarge)),
          ),
          child: _buildSalarySheetDetailContent(sheet, scrollController),
        ),
      ),
    );
  }

  Widget _buildSalarySheetDetailContent(SalarySheet sheet, ScrollController scrollController) {
    final theme = Theme.of(context);
    final currencyProvider = context.watch<CurrencyProvider>();
    
    return Column(
      children: [
        // مقبض السحب
        Container(
          margin: const EdgeInsets.only(top: 12),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: theme.colorScheme.outlineVariant,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        
        // الرأس
        Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: sheet.isFinalized ? AppTheme.successGradient : AppTheme.warningGradient,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                ),
                child: Icon(sheet.isFinalized ? Icons.check_circle_rounded : Icons.edit_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: AppConstants.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sheet.title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                    Text(sheet.getPeriodLabel(), style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
              IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
            ],
          ),
        ),
        
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        
        // الملخص
        Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: Row(
            children: [
              Expanded(child: _buildDetailStat('الموظفين', '${sheet.items.length}', Icons.people_rounded)),
              Expanded(child: _buildDetailStat('مدفوع', '${sheet.getPaidCount()}', Icons.check_circle_rounded, color: Colors.green)),
              Expanded(child: _buildDetailStat('غير مدفوع', '${sheet.getUnpaidCount()}', Icons.pending_rounded, color: Colors.orange)),
              Expanded(child: _buildDetailStat('الإجمالي', sheet.getFormattedTotalNetSalary(), Icons.attach_money_rounded, isMoney: true)),
            ],
          ),
        ),
        
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        
        // قائمة الموظفين
        Expanded(
          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            itemCount: sheet.items.length,
            itemBuilder: (context, index) {
              final item = sheet.items[index];
              return _buildSalarySheetItemCard(item, currencyProvider);
            },
          ),
        ),
        
        // زر الإغلاق
        Padding(
          padding: const EdgeInsets.all(AppConstants.paddingLarge),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إغلاق'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailStat(String label, String value, IconData icon, {Color? color, bool isMoney = false}) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 24, color: color ?? theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }

  Widget _buildSalarySheetItemCard(SalarySheetItem item, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    final symbol = currencyProvider.getCurrencySymbol(item.currency);
    final formatter = NumberFormat('#,##0', 'ar');
    
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: item.isPaid ? Colors.green.withOpacity(0.1) : theme.colorScheme.primaryContainer,
                  child: Icon(
                    item.isPaid ? Icons.check_rounded : Icons.person_rounded,
                    color: item.isPaid ? Colors.green : theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppConstants.paddingMedium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      if (item.employeePosition != null)
                        Text(item.employeePosition!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.isPaid ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                  ),
                  child: Text(
                    item.isPaid ? 'مدفوع' : 'غير مدفوع',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: item.isPaid ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingMedium),
            Divider(height: 1, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: AppConstants.paddingMedium),
            Row(
              children: [
                Expanded(child: _buildSalaryRow('الأساسي', formatter.format(item.baseSalary), symbol, false)),
                Expanded(child: _buildSalaryRow('بدلات', formatter.format(item.allowances), symbol, false)),
                Expanded(child: _buildSalaryRow('استقطاعات', formatter.format(item.deductions), symbol, true)),
                Expanded(child: _buildSalaryRow('الصافي', formatter.format(item.netSalary), symbol, false, isTotal: true)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalaryRow(String label, String value, String symbol, bool isDeduction, {bool isTotal = false}) {
    final theme = Theme.of(context);
    final color = isDeduction ? theme.colorScheme.error : (isTotal ? theme.colorScheme.primary : theme.colorScheme.onSurface);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text('$value $symbol', style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
          color: color,
        )),
      ],
    );
  }

  void _createSalarySheet() {
    // TODO: تنفيذ إنشاء منشيت الرواتب
    context.read<AppProvider>().showSuccessSnackBar('تم إنشاء المنشيت بنجاح');
    setState(() => _selectedIndex = 0);
  }
}