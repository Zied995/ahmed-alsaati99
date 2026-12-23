// شاشة إضافة/تعديل معاملة
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/currency_provider.dart';
import '../providers/employee_provider.dart';
import '../models/transaction.dart';
import '../utils/constants.dart';
import '../utils/app_theme.dart';

class AddTransactionScreen extends StatefulWidget {
  final Transaction? transactionToEdit;
  final String? initialType;

  const AddTransactionScreen({
    super.key,
    this.transactionToEdit,
    this.initialType,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> 
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  
  String _selectedType = AppConstants.transactionTypeIncome;
  String _selectedCurrency = AppConstants.currencyUSD;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _selectedEmployeeId;
  String? _selectedCategory;
  
  bool _isLoading = false;

  // فئات مقترحة
  final List<String> _incomeCategories = [
    'مبيعات', 'خدمات', 'استثمارات', 'أخرى'
  ];
  
  final List<String> _expenseCategories = [
    'إيجار', 'رواتب', 'مشتريات', 'صيانة', 'كهرباء/ماء', 'إنترنت', 'مواصلات', 'أخرى'
  ];
  
  final List<String> _salaryCategories = [
    'راتب أساسي', 'بدلات', 'مكافآت', 'أخرى'
  ];

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    
    _initializeData();
    _animationController.forward();
  }

  void _initializeData() {
    if (widget.transactionToEdit != null) {
      final tx = widget.transactionToEdit!;
      _selectedType = tx.type;
      _selectedCurrency = tx.currency;
      _amountController.text = tx.amount.toString();
      _descriptionController.text = tx.description ?? '';
      _categoryController.text = tx.category ?? '';
      _selectedCategory = tx.category;
      _selectedDate = tx.dateTime;
      _selectedTime = TimeOfDay.fromDateTime(tx.dateTime);
      _selectedEmployeeId = tx.employeeId;
    } else if (widget.initialType != null) {
      _selectedType = widget.initialType!;
    }
    _updateSelectedCategory();
  }

  void _updateSelectedCategory() {
    final categories = _getCategoriesForType(_selectedType);
    if (categories.isNotEmpty) {
      _selectedCategory = categories.first;
      _categoryController.text = _selectedCategory ?? '';
    }
  }

  List<String> _getCategoriesForType(String type) {
    switch (type) {
      case AppConstants.transactionTypeIncome:
        return _incomeCategories;
      case AppConstants.transactionTypeExpense:
        return _expenseCategories;
      case AppConstants.transactionTypeSalary:
        return _salaryCategories;
      default:
        return [];
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );
      
      final transaction = Transaction(
        id: widget.transactionToEdit?.id,
        type: _selectedType,
        amount: double.parse(_amountController.text),
        currency: _selectedCurrency,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        dateTime: dateTime,
        category: _selectedCategory,
        employeeId: _selectedEmployeeId,
      );
      
      final transactionProvider = context.read<TransactionProvider>();
      bool success;
      
      if (widget.transactionToEdit != null) {
        success = await transactionProvider.updateTransaction(transaction);
      } else {
        success = await transactionProvider.addTransaction(transaction);
      }
      
      if (success && mounted) {
        Navigator.of(context).pop(true);
        context.read<AppProvider>().showSuccessSnackBar(
          widget.transactionToEdit != null 
              ? 'تم تحديث المعاملة بنجاح' 
              : 'تم إضافة المعاملة بنجاح',
        );
      }
    } catch (e) {
      if (mounted) {
        context.read<AppProvider>().showErrorSnackBar('حدث خطأ: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final employeeProvider = context.watch<EmployeeProvider>();
    final currencyProvider = context.watch<CurrencyProvider>();
    final isEditing = widget.transactionToEdit != null;
    
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppConstants.borderRadiusXLarge),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                            gradient: _getTypeGradient(_selectedType),
                            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                          ),
                          child: Icon(
                            _getTypeIcon(_selectedType),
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
                                isEditing ? 'تعديل معاملة' : 'معاملة جديدة',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _getTypeLabel(_selectedType),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 28),
                          tooltip: 'إغلاق',
                        ),
                      ],
                    ),
                  ),
                  
                  // خط فاصل
                  Divider(height: 1, color: theme.colorScheme.outlineVariant),
                  
                  // النموذج
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppConstants.paddingLarge),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // نوع المعاملة
                            _buildSectionTitle('نوع المعاملة'),
                            const SizedBox(height: AppConstants.paddingSmall),
                            _buildTypeSelector(),
                            
                            const SizedBox(height: AppConstants.paddingLarge),
                            
                            // العملة
                            _buildSectionTitle('العملة'),
                            const SizedBox(height: AppConstants.paddingSmall),
                            _buildCurrencySelector(),
                            
                            const SizedBox(height: AppConstants.paddingLarge),
                            
                            // المبلغ
                            _buildSectionTitle('المبلغ'),
                            const SizedBox(height: AppConstants.paddingSmall),
                            _buildAmountField(currencyProvider),
                            
                            const SizedBox(height: AppConstants.paddingLarge),
                            
                            // الوصف
                            _buildSectionTitle('الوصف (اختياري)'),
                            const SizedBox(height: AppConstants.paddingSmall),
                            _buildDescriptionField(),
                            
                            const SizedBox(height: AppConstants.paddingLarge),
                            
                            // الفئة
                            _buildSectionTitle('الفئة'),
                            const SizedBox(height: AppConstants.paddingSmall),
                            _buildCategoryField(),
                            
                            const SizedBox(height: AppConstants.paddingLarge),
                            
                            // التاريخ والوقت
                            _buildSectionTitle('التاريخ والوقت'),
                            const SizedBox(height: AppConstants.paddingSmall),
                            _buildDateTimePicker(),
                            
                            // الموظف (للرواتب فقط)
                            if (_selectedType == AppConstants.transactionTypeSalary) ...[
                              const SizedBox(height: AppConstants.paddingLarge),
                              _buildSectionTitle('الموظف'),
                              const SizedBox(height: AppConstants.paddingSmall),
                              _buildEmployeeSelector(employeeProvider),
                            ],
                            
                            const SizedBox(height: AppConstants.paddingXLarge),
                            
                            // زر الحفظ
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: FilledButton(
                                onPressed: _isLoading ? null : _saveTransaction,
                                style: FilledButton.styleFrom(
                                  backgroundColor: _getTypeGradient(_selectedType).colors.first,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : Text(
                                        isEditing ? 'تحديث المعاملة' : 'حفظ المعاملة',
                                        style: theme.textTheme.labelLarge?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                            
                            const SizedBox(height: AppConstants.paddingLarge),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildTypeSelector() {
    final theme = Theme.of(context);
    final types = [
      (AppConstants.transactionTypeIncome, 'داخل', Icons.arrow_downward_rounded, AppTheme.successGradient),
      (AppConstants.transactionTypeExpense, 'خارج', Icons.arrow_upward_rounded, AppTheme.errorGradient),
      (AppConstants.transactionTypeSalary, 'راتب', Icons.payments_rounded, AppTheme.warningGradient),
    ];
    
    return Row(
      children: types.map((type) {
        final isSelected = _selectedType == type.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() {
              _selectedType = type.$1;
              _updateSelectedCategory();
            }),
            child: AnimatedContainer(
              duration: AppConstants.animationDurationShort,
              margin: EdgeInsets.only(right: type.$1 == types.last.$1 ? 0 : AppConstants.paddingSmall),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: isSelected ? type.$4 : null,
                color: isSelected ? null : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                border: Border.all(
                  color: isSelected ? Colors.transparent : theme.colorScheme.outlineVariant,
                ),
                boxShadow: isSelected ? [
                  BoxShadow(
                    color: type.$4.colors.first.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ] : null,
              ),
              child: Column(
                children: [
                  Icon(
                    type.$3,
                    color: isSelected ? Colors.white : theme.colorScheme.onSurfaceVariant,
                    size: 22,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    type.$2,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCurrencySelector() {
    final theme = Theme.of(context);
    final currencies = [
      (AppConstants.currencyUSD, 'دولار أمريكي', '\$'),
      (AppConstants.currencyIQD, 'دينار عراقي', 'د.ع'),
    ];
    
    return Row(
      children: currencies.map((currency) {
        final isSelected = _selectedCurrency == currency.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedCurrency = currency.$1),
            child: AnimatedContainer(
              duration: AppConstants.animationDurationShort,
              margin: EdgeInsets.only(right: currency.$1 == currencies.last.$1 ? 0 : AppConstants.paddingSmall),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: isSelected ? AppTheme.primaryGradient : null,
                color: isSelected ? null : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                border: Border.all(
                  color: isSelected ? Colors.transparent : theme.colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    currency.$3,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    currency.$2,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isSelected ? Colors.white.withOpacity(0.9) : theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAmountField(CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    final symbol = currencyProvider.getCurrencySymbol(_selectedCurrency);
    final decimals = currencyProvider.getCurrencyDecimals(_selectedCurrency);
    
    return TextFormField(
      controller: _amountController,
      keyboardType: TextInputType.numberWithOptions(decimal: decimals > 0),
      inputFormatters: decimals > 0 
          ? [DecimalTextInputFormatter(decimals)]
          : null,
      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        prefixIcon: Container(
          margin: const EdgeInsets.all(AppConstants.paddingMedium),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          ),
          child: Text(
            symbol,
            style: theme.textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        hintText: '0'.padRight(decimals > 0 ? decimals + 1 : 0, decimals > 0 ? '.0' : ''),
        hintStyle: theme.textTheme.headlineMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant.withOpacity(0.3),
          fontWeight: FontWeight.w400,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        filled: true,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى إدخال المبلغ';
        }
        final amount = double.tryParse(value);
        if (amount == null || amount <= 0) {
          return 'يرجى إدخال مبلغ صحيح';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    final theme = Theme.of(context);
    
    return TextFormField(
      controller: _descriptionController,
      maxLines: 2,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: 'مثال: راتب شهر يناير، شراء مواد، بيع منتجات...',
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        filled: true,
        prefixIcon: Icon(
          Icons.description_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildCategoryField() {
    final theme = Theme.of(context);
    final categories = _getCategoriesForType(_selectedType);
    
    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      items: categories.map((category) => DropdownMenuItem(
        value: category,
        child: Text(category, style: theme.textTheme.bodyLarge),
      )).toList(),
      onChanged: (value) => setState(() {
        _selectedCategory = value;
        _categoryController.text = value ?? '';
      }),
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.category_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        filled: true,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى اختيار الفئة';
        }
        return null;
      },
    );
  }

  Widget _buildDateTimePicker() {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_rounded, color: theme.colorScheme.primary, size: 20),
                  const SizedBox(width: AppConstants.paddingMedium),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'التاريخ',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        DateFormat('yyyy/MM/dd', 'ar').format(_selectedDate),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppConstants.paddingMedium),
        Expanded(
          child: InkWell(
            onTap: _pickTime,
            child: Container(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time_rounded, color: theme.colorScheme.primary, size: 20),
                  const SizedBox(width: AppConstants.paddingMedium),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الوقت',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        _selectedTime.format(context),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmployeeSelector(EmployeeProvider employeeProvider) {
    final theme = Theme.of(context);
    final employees = employeeProvider.activeEmployees;
    
    if (employees.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        decoration: BoxDecoration(
          color: theme.colorScheme.warningContainer.withOpacity(0.5),
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          border: Border.all(color: theme.colorScheme.warning),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: theme.colorScheme.warning),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: Text(
                'لا يوجد موظفين نشطين. يرجى إضافة موظفين أولاً من قسم الرواتب.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onWarningContainer,
                ),
              ),
            ),
          ],
        ),
      );
    }
    
    return DropdownButtonFormField<String>(
      value: _selectedEmployeeId,
      items: employees.map((employee) => DropdownMenuItem(
        value: employee.id.toString(),
        child: Text(
          '${employee.name} ${employee.position != null ? '(${employee.position})' : ''}',
          style: theme.textTheme.bodyLarge,
        ),
      )).toList(),
      onChanged: (value) => setState(() => _selectedEmployeeId = value),
      decoration: InputDecoration(
        prefixIcon: Icon(
          Icons.person_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        ),
        filled: true,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'يرجى اختيار الموظف';
        }
        return null;
      },
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('ar', 'AE'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppTheme.primaryColor,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppTheme.primaryColor,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() => _selectedTime = picked);
    }
  }

  LinearGradient _getTypeGradient(String type) {
    switch (type) {
      case AppConstants.transactionTypeIncome:
        return AppTheme.successGradient;
      case AppConstants.transactionTypeExpense:
        return AppTheme.errorGradient;
      case AppConstants.transactionTypeSalary:
        return AppTheme.warningGradient;
      default:
        return AppTheme.primaryGradient;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case AppConstants.transactionTypeIncome:
        return Icons.arrow_downward_rounded;
      case AppConstants.transactionTypeExpense:
        return Icons.arrow_upward_rounded;
      case AppConstants.transactionTypeSalary:
        return Icons.payments_rounded;
      default:
        return Icons.attach_money_rounded;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case AppConstants.transactionTypeIncome:
        return 'معاملة دخل';
      case AppConstants.transactionTypeExpense:
        return 'معاملة مصروف';
      case AppConstants.transactionTypeSalary:
        return 'معاملة راتب';
      default:
        return 'معاملة';
    }
  }
}

// محرر نص عشري
class DecimalTextInputFormatter extends TextInputFormatter {
  final int decimalDigits;

  DecimalTextInputFormatter(this.decimalDigits);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    
    final regex = RegExp(r'^\d*\.?\d{0,$decimalDigits}$');
    if (!regex.hasMatch(newValue.text)) {
      return oldValue;
    }
    
    return newValue;
  }
}