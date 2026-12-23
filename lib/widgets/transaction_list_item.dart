// ويدجت عنصر معاملة في القائمة
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../providers/currency_provider.dart';
import '../utils/constants.dart';
import '../utils/app_theme.dart';

class TransactionListItem extends StatelessWidget {
  final Transaction transaction;
  final CurrencyProvider currencyProvider;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showCurrency;
  final bool compact;

  const TransactionListItem({
    super.key,
    required this.transaction,
    required this.currencyProvider,
    this.onTap,
    this.onLongPress,
    this.showCurrency = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIncome = transaction.isIncome;
    final isExpense = transaction.isExpense;
    final isSalary = transaction.isSalary;
    
    final Color typeColor = isIncome 
        ? const Color(0xFF10B981) 
        : isExpense 
            ? const Color(0xFFEF4444) 
            : const Color(0xFFF59E0B);
    
    final IconData typeIcon = isIncome 
        ? Icons.arrow_downward_rounded 
        : isExpense 
            ? Icons.arrow_upward_rounded 
            : Icons.payments_rounded;
    
    final LinearGradient typeGradient = isIncome 
        ? AppTheme.successGradient 
        : isExpense 
            ? AppTheme.errorGradient 
            : AppTheme.warningGradient;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppConstants.paddingSmall),
          padding: EdgeInsets.all(compact ? AppConstants.paddingSmall : AppConstants.paddingMedium),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withOpacity(0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.shadowColor.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // دائرة نوع المعاملة
              Container(
                width: compact ? 40 : 48,
                height: compact ? 40 : 48,
                decoration: BoxDecoration(
                  gradient: typeGradient,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                  boxShadow: [
                    BoxShadow(
                      color: typeColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  typeIcon,
                  color: Colors.white,
                  size: compact ? 20 : 24,
                ),
              ),
              
              const SizedBox(width: AppConstants.paddingMedium),
              
              // تفاصيل المعاملة
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            transaction.description ?? _getDefaultDescription(),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (transaction.category != null && !compact) ...[
                          const SizedBox(width: AppConstants.paddingSmall),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: typeColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                            ),
                            child: Text(
                              transaction.category!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: typeColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    
                    const SizedBox(height: 4),
                    
                    Row(
                      children: [
                        // التاريخ والوقت
                        Icon(
                          Icons.access_time_rounded,
                          size: compact ? 12 : 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${transaction.getFormattedDate()} • ${transaction.getFormattedTime()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        
                        if (!compact && transaction.employeeId != null) ...[
                          const SizedBox(width: AppConstants.paddingMedium),
                          Icon(
                            Icons.person_rounded,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'موظف: ${transaction.employeeId}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              
              // المبلغ
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isIncome ? '+' : '-'}${transaction.getFormattedAmount(showCurrency: showCurrency)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: typeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!compact && showCurrency)
                    Text(
                      currencyProvider.getCurrencyName(transaction.currency),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDefaultDescription() {
    if (transaction.isIncome) return 'دخل';
    if (transaction.isExpense) return 'مصروف';
    if (transaction.isSalary) return 'راتب';
    return 'معاملة';
  }
}

// ويدجت قائمة معاملات مع تجميع حسب التاريخ
class TransactionListSection extends StatelessWidget {
  final List<Transaction> transactions;
  final CurrencyProvider currencyProvider;
  final Function(Transaction)? onTransactionTap;
  final Function(Transaction)? onTransactionLongPress;

  const TransactionListSection({
    super.key,
    required this.transactions,
    required this.currencyProvider,
    this.onTransactionTap,
    this.onTransactionLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (transactions.isEmpty) {
      return const SizedBox.shrink();
    }
    
    // تجميع المعاملات حسب التاريخ
    final Map<String, List<Transaction>> groupedTransactions = {};
    for (final transaction in transactions) {
      final dateKey = transaction.getFormattedDate();
      groupedTransactions.putIfAbsent(dateKey, () => []).add(transaction);
    }
    
    // ترتيب التواريخ تنازلياً
    final sortedDates = groupedTransactions.keys.toList()
      ..sort((a, b) => b.compareTo(a));
    
    return Column(
      children: sortedDates.map((date) {
        final dayTransactions = groupedTransactions[date]!;
        final dayTotal = dayTransactions.fold(0.0, (sum, t) {
          if (t.isIncome) return sum + t.amount;
          return sum - t.amount;
        });
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رأس اليوم
            Container(
              margin: const EdgeInsets.symmetric(vertical: AppConstants.paddingSmall),
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingMedium,
                vertical: AppConstants.paddingSmall,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    date,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${dayTotal >= 0 ? '+' : ''}${currencyProvider.formatAmount(dayTotal, dayTransactions.first.currency)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: dayTotal >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            
            // معاملات اليوم
            ...dayTransactions.map((transaction) => TransactionListItem(
              transaction: transaction,
              currencyProvider: currencyProvider,
              onTap: () => onTransactionTap?.call(transaction),
              onLongPress: () => onTransactionLongPress?.call(transaction),
            )),
          ],
        );
      }).toList(),
    );
  }
}