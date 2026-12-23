// شاشة إدارة الموظفين
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
#include '../providers/employee_provider.dart'
#include '../providers/currency_provider.dart'
#include '../models/employee.dart'
#include '../utils/constants.dart'
#include '../utils/app_theme.dart'

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showOnlyActive = true;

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
    
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text);
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final employeeProvider = context.watch<EmployeeProvider>();
    final currencyProvider = context.watch<CurrencyProvider>();
    final employees = _showOnlyActive ? employeeProvider.activeEmployees : employeeProvider.employees;
    final filteredEmployees = _searchQuery.isEmpty 
        ? employees 
        : employees.where((e) => 
            e.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (e.position?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
          ).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الموظفين'),
        actions: [
          IconButton(
            icon: Icon(_showOnlyActive ? Icons.filter_list_rounded : Icons.filter_list_off_rounded),
            onPressed: () => setState(() => _showOnlyActive = !_showOnlyActive),
            tooltip: _showOnlyActive ? 'إظهار الجميع' : 'إخفاء غير النشطين',
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded),
            onPressed: _exportEmployees,
            tooltip: 'تصدير الموظفين',
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                // شريط البحث
                Padding(
                  padding: const EdgeInsets.all(AppConstants.paddingMedium),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'البحث عن موظف...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () => _searchController.clear(),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                      ),
                      filled: true,
                    ),
                  ),
                ),
                
                // الإحصائيات
                _buildStatsRow(employeeProvider, currencyProvider),
                
                // قائمة الموظفين
                Expanded(
                  child: employeeProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : filteredEmployees.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              padding: const EdgeInsets.all(AppConstants.paddingMedium),
                              itemCount: filteredEmployees.length,
                              itemBuilder: (context, index) {
                                final employee = filteredEmployees[index];
                                return _buildEmployeeCard(employee, currencyProvider);
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddEmployeeDialog,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('إضافة موظف'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
    );
  }

  Widget _buildStatsRow(EmployeeProvider provider, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    final activeCount = provider.activeEmployees.length;
    final totalCount = provider.employees.length;
    final inactiveCount = totalCount - activeCount;
    
    final totalSalaryUSD = provider.activeEmployees
        .where((e) => e.currency == AppConstants.currencyUSD)
        .fold(0.0, (sum, e) => sum + e.baseSalary);
    final totalSalaryIQD = provider.activeEmployees
        .where((e) => e.currency == AppConstants.currencyIQD)
        .fold(0.0, (sum, e) => sum + e.baseSalary);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Expanded(child: _buildStatItem('نشط', '$activeCount', Icons.person_rounded, Colors.green)),
          Container(width: 1, height: 40, color: theme.colorScheme.outlineVariant),
          Expanded(child: _buildStatItem('غير نشط', '$inactiveCount', Icons.person_off_rounded, Colors.orange)),
          Container(width: 1, height: 40, color: theme.colorScheme.outlineVariant),
          Expanded(child: _buildStatItem('إجمالي', '$totalCount', Icons.group_rounded, theme.colorScheme.primary)),
          Container(width: 1, height: 40, color: theme.colorScheme.outlineVariant),
          Expanded(
            child: Column(
              children: [
                Text('الرواتب (${currencyProvider.getCurrencySymbol(AppConstants.currencyUSD)})', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text(currencyProvider.formatAmount(totalSalaryUSD, AppConstants.currencyUSD), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Container(width: 1, height: 40, color: theme.colorScheme.outlineVariant),
          Expanded(
            child: Column(
              children: [
                Text('الرواتب (${currencyProvider.getCurrencySymbol(AppConstants.currencyIQD)})', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text(currencyProvider.formatAmount(totalSalaryIQD, AppConstants.currencyIQD), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: color)),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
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
              child: Icon(Icons.people_outline_rounded, size: 60, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: AppConstants.paddingLarge),
            Text(_searchQuery.isNotEmpty ? 'لا توجد نتائج' : 'لا يوجد موظفين', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppConstants.paddingSmall),
            Text(
              _searchQuery.isNotEmpty 
                  ? 'جرب البحث بكلمات مختلفة'
                  : 'ابدأ بإضافة أول موظف لفريقك',
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (_searchQuery.isEmpty) ...[
              const SizedBox(height: AppConstants.paddingLarge),
              FilledButton.icon(
                onPressed: _showAddEmployeeDialog,
                icon: const Icon(Icons.person_add_rounded),
                label: const Text('إضافة موظف جديد'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeCard(Employee employee, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    final symbol = currencyProvider.getCurrencySymbol(employee.currency);
    final isActive = employee.isActive;
    
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingSmall),
      child: InkWell(
        onTap: () => _showEmployeeDetail(employee),
        onLongPress: () => _showEmployeeOptions(employee),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingMedium),
          child: Row(
            children: [
              // صورة الموظف
              CircleAvatar(
                radius: 28,
                backgroundColor: isActive 
                    ? theme.colorScheme.primaryContainer 
                    : theme.colorScheme.surfaceContainerHighest,
                child: Text(
                  employee.name.isNotEmpty ? employee.name[0].toUpperCase() : '?',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isActive ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              
              const SizedBox(width: AppConstants.paddingMedium),
              
              // معلومات الموظف
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            employee.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isActive ? null : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                          ),
                          child: Text(
                            isActive ? 'نشط' : 'غير نشط',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isActive ? Colors.green : Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    if (employee.position != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.work_rounded, size: 14, color: theme.colorScheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Text(employee.position!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ],
                    
                    const SizedBox(height: 4),
                    
                    Row(
                      children: [
                        Icon(Icons.attach_money_rounded, size: 14, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text('${currencyProvider.formatAmount(employee.baseSalary, employee.currency)}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 12),
                        Icon(Icons.calendar_today_rounded, size: 14, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text('منذ ${DateFormat('yyyy/MM/dd', 'ar').format(employee.hireDate)}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ],
                ),
              ),
              
              // أزرار الإجراءات
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert_rounded, color: theme.colorScheme.onSurfaceVariant),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(children: [Icon(Icons.edit_rounded, size: 20, color: theme.colorScheme.primary), const SizedBox(width: 8), const Text('تعديل')]),
                  ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Row(children: [
                      Icon(isActive ? Icons.block_rounded : Icons.check_circle_rounded, size: 20, color: isActive ? Colors.orange : Colors.green),
                      const SizedBox(width: 8),
                      Text(isActive ? 'تعطيل' : 'تفعيل'),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'salary',
                    child: Row(children: [Icon(Icons.payments_rounded, size: 20, color: theme.colorScheme.secondary), const SizedBox(width: 8), const Text('إضافة راتب')]),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [Icon(Icons.delete_rounded, size: 20, color: theme.colorScheme.error), const SizedBox(width: 8), Text('حذف', style: TextStyle(color: theme.colorScheme.error))]),
                  ),
                ],
                onSelected: (value) => _handleEmployeeAction(value, employee),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddEmployeeDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.6,
        builder: (context, scrollController) => _buildEmployeeForm(),
      ),
    );
  }

  Widget _buildEmployeeForm({Employee? employee}) {
    final theme = Theme.of(context);
    final isEditing = employee != null;
    final employeeProvider = context.read<EmployeeProvider>();
    
    final nameController = TextEditingController(text: employee?.name ?? '');
    final positionController = TextEditingController(text: employee?.position ?? '');
    final phoneController = TextEditingController(text: employee?.phone ?? '');
    final emailController = TextEditingController(text: employee?.email ?? '');
    final addressController = TextEditingController(text: employee?.address ?? '');
    final salaryController = TextEditingController(text: employee?.baseSalary.toString() ?? '');
    final notesController = TextEditingController(text: employee?.notes ?? '');
    
    String selectedCurrency = employee?.currency ?? AppConstants.currencyUSD;
    DateTime hireDate = employee?.hireDate ?? DateTime.now();
    bool isActive = employee?.isActive ?? true;
    
    return StatefulBuilder(
      builder: (context, setState) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppConstants.borderRadiusXLarge)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(AppConstants.paddingLarge),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                    ),
                    child: Icon(isEditing ? Icons.edit_rounded : Icons.person_add_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isEditing ? 'تعديل موظف' : 'موظف جديد', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                        Text(isEditing ? employee.name : 'إضافة موظف جديد للفريق', style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
                ],
              ),
            ),
            
            Divider(height: 1, color: theme.colorScheme.outlineVariant),
            
            Flexible(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFormSection('معلومات شخصية', [
                      _buildTextField('الاسم الكامل', 'مثال: أحمد محمد', nameController, Icons.person_rounded, required: true),
                      _buildTextField('المنصب', 'مثال: محاسب، مدير، عامل', positionController, Icons.work_rounded),
                      _buildTextField('الهاتف', 'مثال: 07xxxxxxxx', phoneController, Icons.phone_rounded, keyboardType: TextInputType.phone),
                      _buildTextField('البريد الإلكتروني', 'مثال: ahmed@email.com', emailController, Icons.email_rounded, keyboardType: TextInputType.emailAddress),
                      _buildTextField('العنوان', 'العنوان الكامل', addressController, Icons.location_on_rounded, maxLines: 2),
                    ]),
                    
                    _buildFormSection('معلومات الوظيفية', [
                      Row(
                        children: [
                          Expanded(
                            child: _buildCurrencySelectorField(selectedCurrency, (value) => setState(() => selectedCurrency = value!)),
                          ),
                          const SizedBox(width: AppConstants.paddingMedium),
                          Expanded(
                            child: _buildDateField('تاريخ التعيين', hireDate, (date) => setState(() => hireDate = date)),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                      _buildTextField('الراتب الأساسي', '0', salaryController, Icons.attach_money_rounded, keyboardType: TextInputType.number, required: true),
                    ]),
                    
                    _buildFormSection('ملاحظات', [
                      _buildTextField('ملاحظات إضافية', 'أي ملاحظات عن الموظف', notesController, Icons.note_rounded, maxLines: 3),
                    ]),
                    
                    SwitchListTile(
                      secondary: _buildIconContainer(Icons.toggle_on_rounded),
                      title: Text('موظف نشط', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      value: isActive,
                      onChanged: (value) => setState(() => isActive = value),
                      activeColor: theme.colorScheme.primary,
                    ),
                    
                    const SizedBox(height: AppConstants.paddingXLarge),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: FilledButton(
                        onPressed: () => _saveEmployee(
                          employee,
                          nameController.text,
                          positionController.text,
                          phoneController.text,
                          emailController.text,
                          addressController.text,
                          double.tryParse(salaryController.text) ?? 0,
                          selectedCurrency,
                          hireDate,
                          isActive,
                          notesController.text,
                        ),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge)),
                        ),
                        child: Text(
                          isEditing ? 'حفظ التغييرات' : 'إضافة الموظف',
                          style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection(String title, List<Widget> children) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppConstants.paddingMedium),
        ...children,
        const SizedBox(height: AppConstants.paddingLarge),
      ],
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, IconData icon, {TextInputType? keyboardType, int maxLines = 1, bool required = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: theme.colorScheme.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium)),
          filled: true,
        ),
        validator: required ? (value) => value == null || value.isEmpty ? 'حقل مطلوب' : null : null,
      ),
    );
  }

  Widget _buildCurrencySelectorField(String value, ValueChanged<String?> onChanged) {
    final theme = Theme.of(context);
    return DropdownButtonFormField<String>(
      value: value,
      items: [
        DropdownMenuItem(value: AppConstants.currencyUSD, child: Text('دولار أمريكي (\$)')),
        DropdownMenuItem(value: AppConstants.currencyIQD, child: Text('دينار عراقي (د.ع)')),
      ],
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: 'العملة',
        prefixIcon: Icon(Icons.monetization_on_rounded, color: theme.colorScheme.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium)),
        filled: true,
      ),
    );
  }

  Widget _buildDateField(String label, DateTime date, ValueChanged<DateTime> onChanged) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (picked != null) onChanged(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(Icons.calendar_today_rounded, color: theme.colorScheme.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium)),
          filled: true,
        ),
        child: Text(DateFormat('yyyy/MM/dd', 'ar').format(date), style: theme.textTheme.bodyLarge),
      ),
    );
  }

  Future<void> _saveEmployee(
    Employee? existingEmployee,
    String name,
    String position,
    String phone,
    String email,
    String address,
    double salary,
    String currency,
    DateTime hireDate,
    bool isActive,
    String notes,
  ) async {
    if (name.trim().isEmpty) {
      context.read<AppProvider>().showErrorSnackBar('يرجى إدخال الاسم');
      return;
    }
    if (salary <= 0) {
      context.read<AppProvider>().showErrorSnackBar('يرجى إدخال راتب صحيح');
      return;
    }
    
    final employeeProvider = context.read<EmployeeProvider>();
    
    final employee = Employee(
      id: existingEmployee?.id,
      name: name.trim(),
      position: position.isEmpty ? null : position.trim(),
      baseSalary: salary,
      currency: currency,
      phone: phone.isEmpty ? null : phone.trim(),
      email: email.isEmpty ? null : email.trim(),
      address: address.isEmpty ? null : address.trim(),
      hireDate: hireDate,
      isActive: isActive,
      notes: notes.isEmpty ? null : notes.trim(),
    );
    
    bool success;
    if (existingEmployee != null) {
      success = await employeeProvider.updateEmployee(employee);
    } else {
      success = await employeeProvider.addEmployee(employee);
    }
    
    if (success && mounted) {
      Navigator.of(context).pop();
      context.read<AppProvider>().showSuccessSnackBar(
        existingEmployee != null ? 'تم تحديث الموظف بنجاح' : 'تم إضافة الموظف بنجاح',
      );
    } else if (mounted) {
      context.read<AppProvider>().showErrorSnackBar('فشل في حفظ الموظف');
    }
  }

  void _showEmployeeDetail(Employee employee) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.8,
        minChildSize: 0.4,
        builder: (context, scrollController) => _buildEmployeeDetailSheet(employee),
      ),
    );
  }

  Widget _buildEmployeeDetailSheet(Employee employee) {
    final theme = Theme.of(context);
    final currencyProvider = context.watch<CurrencyProvider>();
    
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppConstants.borderRadiusXLarge)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingLarge),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    employee.name[0].toUpperCase(),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.paddingMedium),
                Text(employee.name, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                if (employee.position != null)
                  Text(employee.position!, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: employee.isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                  ),
                  child: Text(
                    employee.isActive ? 'نشط' : 'غير نشط',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: employee.isActive ? Colors.green : Colors.grey,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.paddingLarge),
              children: [
                _buildDetailRow('الراتب الأساسي', currencyProvider.formatAmount(employee.baseSalary, employee.currency), Icons.attach_money_rounded),
                _buildDetailRow('العملة', currencyProvider.getCurrencyName(employee.currency), Icons.monetization_on_rounded),
                _buildDetailRow('تاريخ التعيين', DateFormat('yyyy/MM/dd', 'ar').format(employee.hireDate), Icons.calendar_today_rounded),
                if (employee.phone != null) _buildDetailRow('الهاتف', employee.phone!, Icons.phone_rounded),
                if (employee.email != null) _buildDetailRow('البريد الإلكتروني', employee.email!, Icons.email_rounded),
                if (employee.address != null) _buildDetailRow('العنوان', employee.address!, Icons.location_on_rounded),
                if (employee.notes != null) _buildDetailRow('ملاحظات', employee.notes!, Icons.note_rounded),
                _buildDetailRow('تاريخ الإضافة', DateFormat('yyyy/MM/dd HH:mm', 'ar').format(employee.createdAt), Icons.history_rounded),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingSmall),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 22),
          ),
          const SizedBox(width: AppConstants.paddingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                Text(value, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEmployeeOptions(Employee employee) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppConstants.paddingLarge),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppConstants.borderRadiusXLarge)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('خيارات الموظف', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppConstants.paddingLarge),
            ListTile(
              leading: Icon(Icons.edit_rounded, color: Theme.of(context).colorScheme.primary),
              title: const Text('تعديل'),
              onTap: () {
                Navigator.of(context).pop();
                _editEmployee(employee);
              },
            ),
            ListTile(
              leading: Icon(employee.isActive ? Icons.block_rounded : Icons.check_circle_rounded, 
                color: employee.isActive ? Colors.orange : Colors.green),
              title: Text(employee.isActive ? 'تعطيل' : 'تفعيل'),
              onTap: () {
                Navigator.of(context).pop();
                _toggleEmployeeStatus(employee);
              },
            ),
            ListTile(
              leading: Icon(Icons.payments_rounded, color: Theme.of(context).colorScheme.secondary),
              title: const Text('إضافة راتب'),
              onTap: () {
                Navigator.of(context).pop();
                _addSalaryForEmployee(employee);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_rounded, color: Theme.of(context).colorScheme.error),
              title: Text('حذف', style: TextStyle(color: Theme.of(context).colorScheme.error)),
              onTap: () {
                Navigator.of(context).pop();
                _deleteEmployee(employee);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _editEmployee(Employee employee) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.6,
        builder: (context, scrollController) => _buildEmployeeForm(employee: employee),
      ),
    );
  }

  Future<void> _toggleEmployeeStatus(Employee employee) async {
    final employeeProvider = context.read<EmployeeProvider>();
    final updatedEmployee = employee.copyWith(isActive: !employee.isActive);
    final success = await employeeProvider.updateEmployee(updatedEmployee);
    
    if (success && mounted) {
      context.read<AppProvider>().showSuccessSnackBar(
        employee.isActive ? 'تم تعطيل الموظف' : 'تم تفعيل الموظف',
      );
    } else if (mounted) {
      context.read<AppProvider>().showErrorSnackBar('فشل في تحديث حالة الموظف');
    }
  }

  void _addSalaryForEmployee(Employee employee) {
    // يمكن فتح شاشة إضافة معاملة راتب مع تحديد الموظف
    Navigator.of(context).pushNamed(
      AppRouter.addTransactionRoute,
      arguments: {
        'initialType': AppConstants.transactionTypeSalary,
        'employeeId': employee.id.toString(),
      },
    );
  }

  Future<void> _deleteEmployee(Employee employee) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف الموظف "${employee.name}"؟'),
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
      final employeeProvider = context.read<EmployeeProvider>();
      final success = await employeeProvider.deleteEmployee(employee.id!);
      
      if (success && mounted) {
        context.read<AppProvider>().showSuccessSnackBar('تم حذف الموظف');
      } else if (mounted) {
        context.read<AppProvider>().showErrorSnackBar('فشل في حذف الموظف');
      }
    }
  }

  void _exportEmployees() {
    context.read<AppProvider>().showSuccessSnackBar('سيتم إضافة تصدير الموظفين قريباً');
  }

  Widget _buildIconContainer(IconData icon) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: theme.colorScheme.primary, size: 22),
    );
  }
}