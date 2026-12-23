// شاشة التقارير
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/transaction_provider.dart';
import '../providers/currency_provider.dart'
#include '../utils/constants.dart';
#include '../utils/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  String _selectedPeriod = 'month'; // week, month, year, all
  String _selectedCurrency = AppConstants.currencyUSD;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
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

  void _updateDateRange() {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 'week':
        _startDate = now.subtract(const Duration(days: 7));
        _endDate = now;
        break;
      case 'month':
        _startDate = DateTime(now.year, now.month, 1);
        _endDate = now;
        break;
      case 'year':
        _startDate = DateTime(now.year, 1, 1);
        _endDate = now;
        break;
      case 'all':
        _startDate = DateTime(2020);
        _endDate = now;
        break;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transactionProvider = context.watch<TransactionProvider>();
    final currencyProvider = context.watch<CurrencyProvider>();
    
    // تصفية المعاملات حسب الفترة المحددة
    final filteredTransactions = transactionProvider.transactions.where((t) {
      if (t.currency != _selectedCurrency) return false;
      return t.dateTime.isAfter(_startDate.subtract(const Duration(days: 1))) && 
             t.dateTime.isBefore(_endDate.add(const Duration(days: 1)));
    }).toList();
    
    // حساب الإجماليات
    final income = filteredTransactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
    final expense = filteredTransactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
    final salary = filteredTransactions
        .where((t) => t.isSalary)
        .fold(0.0, (sum, t) => sum + t.amount);
    final balance = income - expense - salary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير والإحصائيات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: _showFilterDialog,
            tooltip: 'فلترة',
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // محدد الفترة والعملة
                  _buildPeriodSelector(),
                  const SizedBox(height: AppConstants.paddingMedium),
                  _buildCurrencySelector(),
                  
                  const SizedBox(height: AppConstants.paddingLarge),
                  
                  // بطاقات الملخص
                  _buildSummaryCards(income, expense, salary, balance, currencyProvider),
                  
                  const SizedBox(height: AppConstants.paddingLarge),
                  
                  // الرسم البياني
                  _buildChart(filteredTransactions, currencyProvider),
                  
                  const SizedBox(height: AppConstants.paddingLarge),
                  
                  // تفصيل حسب الفئة
                  _buildCategoryBreakdown(filteredTransactions, currencyProvider),
                  
                  const SizedBox(height: AppConstants.paddingLarge),
                  
                  // قائمة المعاملات
                  _buildTransactionList(filteredTransactions, currencyProvider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodSelector() {
    final theme = Theme.of(context);
    final periods = [
      ('week', 'أسبوع', Icons.date_range_rounded),
      ('month', 'شهر', Icons.calendar_month_rounded),
      ('year', 'سنة', Icons.calendar_today_rounded),
      ('all', 'الكل', Icons.all_inclusive_rounded),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الفترة الزمنية', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppConstants.paddingSmall),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: periods.map((period) {
              final isSelected = _selectedPeriod == period.$1;
              return Padding(
                padding: EdgeInsets.only(right: period.$1 == periods.last.$1 ? 0 : AppConstants.paddingSmall),
                child: FilterChip(
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedPeriod = period.$1;
                      _updateDateRange();
                    });
                  },
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(period.$3, size: 16),
                      const SizedBox(width: 4),
                      Text(period.$2),
                    ],
                  ),
                  selectedColor: theme.colorScheme.primaryContainer,
                  checkmarkColor: theme.colorScheme.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCurrencySelector() {
    final theme = Theme.of(context);
    final currencies = [
      (AppConstants.currencyUSD, 'دولار', '\$'),
      (AppConstants.currencyIQD, 'دينار', 'د.ع'),
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('العملة', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppConstants.paddingSmall),
        Row(
          children: currencies.map((currency) {
            final isSelected = _selectedCurrency == currency.$1;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedCurrency = currency.$1),
                child: AnimatedContainer(
                  duration: AppConstants.animationDurationShort,
                  margin: EdgeInsets.only(right: currency.$1 == currencies.last.$1 ? 0 : AppConstants.paddingSmall),
                  padding: const EdgeInsets.symmetric(vertical: 14),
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
                      Text(currency.$3, style: theme.textTheme.titleLarge?.copyWith(
                        color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      )),
                      Text(currency.$2, style: theme.textTheme.labelSmall?.copyWith(
                        color: isSelected ? Colors.white.withOpacity(0.9) : theme.colorScheme.onSurfaceVariant,
                      )),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSummaryCards(double income, double expense, double salary, double balance, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    final symbol = currencyProvider.getCurrencySymbol(_selectedCurrency);
    final decimals = currencyProvider.getCurrencyDecimals(_selectedCurrency);
    final formatter = NumberFormat('#,##0.${'0' * decimals}', 'ar');
    
    return Row(
      children: [
        Expanded(child: _buildSummaryCard('الدخل', formatter.format(income), symbol, Icons.arrow_downward_rounded, AppTheme.successGradient, true)),
        const SizedBox(width: AppConstants.paddingMedium),
        Expanded(child: _buildSummaryCard('المصروفات', formatter.format(expense), symbol, Icons.arrow_upward_rounded, AppTheme.errorGradient, false)),
        const SizedBox(width: AppConstants.paddingMedium),
        Expanded(child: _buildSummaryCard('الرواتب', formatter.format(salary), symbol, Icons.payments_rounded, AppTheme.warningGradient, false)),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, String symbol, IconData icon, LinearGradient gradient, bool isPositive) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: theme.textTheme.labelLarge?.copyWith(
                color: Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w600,
              )),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingMedium),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(child: Text(value, style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ))),
              const SizedBox(width: 8),
              Text(symbol, style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w600,
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<Transaction> transactions, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    
    // تجميع البيانات حسب اليوم
    final Map<String, Map<String, double>> dailyData = {};
    for (final tx in transactions) {
      final dateKey = DateFormat('MM/dd', 'ar').format(tx.dateTime);
      dailyData.putIfAbsent(dateKey, () => {'income': 0, 'expense': 0, 'salary': 0});
      if (tx.isIncome) dailyData[dateKey]!['income'] = dailyData[dateKey]!['income']! + tx.amount;
      else if (tx.isExpense) dailyData[dateKey]!['expense'] = dailyData[dateKey]!['expense']! + tx.amount;
      else if (tx.isSalary) dailyData[dateKey]!['salary'] = dailyData[dateKey]!['salary']! + tx.amount;
    }
    
    final sortedDates = dailyData.keys.toList()..sort();
    final maxY = sortedDates.fold(0.0, (max, date) {
      final data = dailyData[date]!;
      final total = data['income']! + data['expense']! + data['salary']!;
      return total > max ? total : max;
    });
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الرسم البياني اليومي', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppConstants.paddingMedium),
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: theme.colorScheme.outlineVariant.withOpacity(0.3),
                    strokeWidth: 0.5,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= 0 && value.toInt() < sortedDates.length) {
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: Text(
                              sortedDates[value.toInt()],
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      interval: maxY / 4,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(
                          NumberFormat.compact().format(value),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (sortedDates.length - 1).toDouble(),
                minY: 0,
                maxY: maxY > 0 ? maxY * 1.2 : 100,
                lineBarsData: [
                  _createLineBar(sortedDates, dailyData, 'income', const Color(0xFF10B981), 'الدخل'),
                  _createLineBar(sortedDates, dailyData, 'expense', const Color(0xFFEF4444), 'المصروفات'),
                  _createLineBar(sortedDates, dailyData, 'salary', const Color(0xFFF59E0B), 'الرواتب'),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: theme.colorScheme.surface,
                    tooltipRoundedRadius: 8,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final date = sortedDates[spot.x.toInt()];
                        final data = dailyData[date]!;
                        return LineTooltipItem(
                          '$date\n${spot.barIndex == 0 ? 'الدخل' : spot.barIndex == 1 ? 'المصروفات' : 'الرواتب'}: ${NumberFormat('#,##0', 'ar').format(spot.y)}',
                          theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface) ?? const TextStyle(),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  LineChartBarData _createLineBar(List<String> dates, Map<String, Map<String, double>> data, String key, Color color, String label) {
    final spots = <FlSpot>[];
    for (int i = 0; i < dates.length; i++) {
      spots.add(FlSpot(i.toDouble(), data[dates[i]]?[key] ?? 0));
    }
    
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      gradient: LinearGradient(colors: [color.withOpacity(0.8), color]),
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
          radius: 4,
          color: color,
          strokeWidth: 2,
          strokeColor: Colors.white,
        ),
      ),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.02)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  Widget _buildCategoryBreakdown(List<Transaction> transactions, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    
    // تجميع حسب الفئة
    final Map<String, Map<String, double>> categoryData = {};
    for (final tx in transactions) {
      final category = tx.category ?? 'غير مصنف';
      categoryData.putIfAbsent(category, () => {'income': 0, 'expense': 0, 'salary': 0, 'total': 0});
      if (tx.isIncome) {
        categoryData[category]!['income'] = categoryData[category]!['income']! + tx.amount;
        categoryData[category]!['total'] = categoryData[category]!['total']! + tx.amount;
      } else if (tx.isExpense) {
        categoryData[category]!['expense'] = categoryData[category]!['expense']! + tx.amount;
        categoryData[category]!['total'] = categoryData[category]!['total']! - tx.amount;
      } else if (tx.isSalary) {
        categoryData[category]!['salary'] = categoryData[category]!['salary']! + tx.amount;
        categoryData[category]!['total'] = categoryData[category]!['total']! - tx.amount;
      }
    }
    
    if (categoryData.isEmpty) return const SizedBox();
    
    final sortedCategories = categoryData.entries.toList()
      ..sort((a, b) => b.value['total']!.abs().compareTo(a.value['total']!.abs()));
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تفصيل حسب الفئة', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppConstants.paddingMedium),
          ...sortedCategories.map((entry) {
            final data = entry.value;
            final isPositive = data['total']! >= 0;
            final color = isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444);
            return _buildCategoryRow(
              entry.key,
              data['income'] ?? 0,
              data['expense'] ?? 0,
              data['salary'] ?? 0,
              data['total'] ?? 0,
              color,
              currencyProvider,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(String category, double income, double expense, double salary, double total, Color color, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    final formatter = NumberFormat('#,##0', 'ar');
    final symbol = currencyProvider.getCurrencySymbol(_selectedCurrency);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(category, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600))),
              Text('${total >= 0 ? '+' : ''}${formatter.format(total.abs())} $symbol', 
                style: theme.textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (income > 0) _buildMiniStat('داخل', formatter.format(income), symbol, const Color(0xFF10B981)),
              if (expense > 0) _buildMiniStat('خارج', formatter.format(expense), symbol, const Color(0xFFEF4444)),
              if (salary > 0) _buildMiniStat('رواتب', formatter.format(salary), symbol, const Color(0xFFF59E0B)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, String symbol, Color color) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(right: AppConstants.paddingMedium),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: theme.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w600)),
          Text('$value $symbol', style: theme.textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildTransactionList(List<Transaction> transactions, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    
    if (transactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppConstants.paddingXLarge),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.inbox_rounded, size: 64, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5)),
              const SizedBox(height: 16),
              Text('لا توجد معاملات في هذه الفترة', style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      );
    }
    
    // تجميع حسب التاريخ
    final Map<String, List<Transaction>> grouped = {};
    for (final tx in transactions) {
      final dateKey = tx.getFormattedDate();
      grouped.putIfAbsent(dateKey, () => []).add(tx);
    }
    
    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('المعاملات (${transactions.length})', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppConstants.paddingMedium),
        ...sortedDates.map((date) {
          final dayTransactions = grouped[date]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium, vertical: AppConstants.paddingSmall),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                ),
                child: Text(date, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: AppConstants.paddingSmall),
              ...dayTransactions.map((tx) => _buildTransactionItem(tx, currencyProvider)),
              const SizedBox(height: AppConstants.paddingMedium),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildTransactionItem(Transaction tx, CurrencyProvider currencyProvider) {
    final theme = Theme.of(context);
    final isIncome = tx.isIncome;
    final isExpense = tx.isExpense;
    final isSalary = tx.isSalary;
    final color = isIncome ? const Color(0xFF10B981) : isExpense ? const Color(0xFFEF4444) : const Color(0xFFF59E0B);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            ),
            child: Icon(isIncome ? Icons.arrow_downward : isExpense ? Icons.arrow_upward : Icons.payments, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.description ?? _getDefaultLabel(tx.type), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                Text('${tx.getFormattedTime()} • ${currencyProvider.getCurrencyName(tx.currency)}', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          Text('${isIncome ? '+' : '-'}${tx.getFormattedAmount()}', style: theme.textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  String _getDefaultLabel(String type) {
    switch (type) {
      case AppConstants.transactionTypeIncome: return 'دخل';
      case AppConstants.transactionTypeExpense: return 'مصروف';
      case AppConstants.transactionTypeSalary: return 'راتب';
      default: return 'معاملة';
    }
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        maxChildSize: 0.7,
        minChildSize: 0.4,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppConstants.borderRadiusXLarge)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('فلترة التقارير', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: AppConstants.paddingLarge),
                    // يمكن إضافة المزيد من خيارات الفلترة هنا
                    Text('خيارات الفلترة المتقدمة ستضاف لاحقاً', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}