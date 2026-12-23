// شاشة تفاصيل المعاملة
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/currency_provider.dart';
import '../models/transaction.dart';
import '../utils/constants.dart';
import '../utils/app_theme.dart';

class TransactionDetailScreen extends StatefulWidget {
  final int transactionId;

  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
  });

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> 
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  Transaction? _transaction;
  bool _isLoading = true;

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
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));
    
    _loadTransaction();
  }

  Future<void> _loadTransaction() async {
    final transactionProvider = context.read<TransactionProvider>();
    final transaction = transactionProvider.getTransactionById(widget.transactionId);
    
    setState(() {
      _transaction = transaction;
      _isLoading = false;
    });
    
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
    final currencyProvider = context.watch<CurrencyProvider>();
    
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل المعاملة')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    
    if (_transaction == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل المعاملة')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded, size: 64, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text('المعاملة غير موجودة', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('العودة'),
              ),
            ],
          ),
        ),
      );
    }
    
    final transaction = _transaction!;
    final isIncome = transaction.isIncome;
    final isExpense = transaction.isExpense;
    final isSalary = transaction.isSalary;
    
    final Color typeColor = isIncome 
        ? const Color(0xFF10B981) 
        : isExpense 
            ? const Color(0xFFEF4444) 
            : const Color(0xFFF59E0B);
    
    final LinearGradient typeGradient = isIncome 
        ? AppTheme.successGradient 
        : isExpense 
            ? AppTheme.errorGradient 
            : AppTheme.warningGradient;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Scaffold(
              appBar: AppBar(
                title: const Text('تفاصيل المعاملة'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit_rounded),
                    onPressed: _editTransaction,
                    tooltip: 'تعديل',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_rounded),
                    onPressed: _deleteTransaction,
                    tooltip: 'حذف',
                  ),
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // بطاقة نوع المعاملة والمبلغ
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppConstants.paddingLarge),
                      decoration: BoxDecoration(
                        gradient: typeGradient,
                        borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
                        boxShadow: [
                          BoxShadow(
                            color: typeColor.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                                ),
                                child: Icon(
                                  isIncome ? Icons.arrow_downward_rounded : 
                                  isExpense ? Icons.arrow_upward_rounded : Icons.payments_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.paddingMedium),
                          Text(
                            transaction.getFormattedAmount(),
                            style: theme.textTheme.displayMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppConstants.paddingSmall),
                          Text(
                            _getTypeLabel(transaction.type),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: AppConstants.paddingLarge),
                    
                    // الوصف
                    if (transaction.description != null && transaction.description!.isNotEmpty) ...[
                      _buildDetailCard(
                        'الوصف',
                        transaction.description!,
                        Icons.description_rounded,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                    ],
                    
                    // الفئة
                    if (transaction.category != null && transaction.category!.isNotEmpty) ...[
                      _buildDetailCard(
                        'الفئة',
                        transaction.category!,
                        Icons.category_rounded,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: typeColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                          ),
                          child: Text(
                            transaction.category!,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: typeColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                    ],
                    
                    // التاريخ والوقت
                    _buildDetailCard(
                      'التاريخ والوقت',
                      '${transaction.getFormattedDate()} • ${transaction.getFormattedTime()}',
                      Icons.access_time_rounded,
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                    
                    // العملة
                    _buildDetailCard(
                      'العملة',
                      '${currencyProvider.getCurrencySymbol(transaction.currency)} ${currencyProvider.getCurrencyName(transaction.currency)}',
                      Icons.currency_exchange_rounded,
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                    
                    // الموظف (إذا كان راتب)
                    if (transaction.employeeId != null) ...[
                      _buildDetailCard(
                        'الموظف',
                        transaction.employeeId!,
                        Icons.person_rounded,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                    ],
                    
                    // تواريخ الإنشاء والتحديث
                    _buildDetailCard(
                      'تاريخ الإنشاء',
                      DateFormat('yyyy/MM/dd HH:mm', 'ar').format(transaction.createdAt),
                      Icons.calendar_month_rounded,
                    ),
                    const SizedBox(height: AppConstants.paddingMedium),
                    
                    if (transaction.updatedAt != transaction.createdAt) ...[
                      _buildDetailCard(
                        'آخر تحديث',
                        DateFormat('yyyy/MM/dd HH:mm', 'ar').format(transaction.updatedAt),
                        Icons.update_rounded,
                      ),
                      const SizedBox(height: AppConstants.paddingMedium),
                    ],
                    
                    const SizedBox(height: AppConstants.paddingXLarge),
                    
                    // أزرار الإجراءات
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _editTransaction,
                            icon: const Icon(Icons.edit_rounded),
                            label: const Text('تعديل'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppConstants.paddingMedium),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _deleteTransaction,
                            icon: const Icon(Icons.delete_rounded),
                            label: const Text('حذف'),
                            style: FilledButton.styleFrom(
                              backgroundColor: theme.colorScheme.error,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailCard(String title, String value, IconData icon, {Widget? trailing}) {
    final theme = Theme.of(context);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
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
                Text(
                  title,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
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

  void _editTransaction() {
    Navigator.of(context).pushNamed(
      AppRouter.addTransactionRoute,
      arguments: {'transaction': _transaction},
    );
  }

  Future<void> _deleteTransaction() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذه المعاملة؟ لا يمكن التراجع عن هذا الإجراء.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    
    if (confirmed == true && mounted) {
      final transactionProvider = context.read<TransactionProvider>();
      final success = await transactionProvider.deleteTransaction(widget.transactionId);
      
      if (success && mounted) {
        Navigator.of(context).pop(true);
        context.read<AppProvider>().showSuccessSnackBar('تم حذف المعاملة بنجاح');
      } else if (mounted) {
        context.read<AppProvider>().showErrorSnackBar('فشل في حذف المعاملة');
      }
    }
  }
}