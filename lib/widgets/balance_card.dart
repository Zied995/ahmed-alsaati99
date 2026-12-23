// بطاقة الرصيد - ويدجت مخصص لعرض الرصيد الإجمالي
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/currency_provider.dart';
import '../utils/constants.dart';
import '../utils/app_theme.dart';

class BalanceCard extends StatefulWidget {
  final double incomeUSD;
  final double expenseUSD;
  final double salaryUSD;
  final double incomeIQD;
  final double expenseIQD;
  final double salaryIQD;
  final CurrencyProvider currencyProvider;

  const BalanceCard({
    super.key,
    required this.incomeUSD,
    required this.expenseUSD,
    required this.salaryUSD,
    required this.incomeIQD,
    required this.expenseIQD,
    required this.salaryIQD,
    required this.currencyProvider,
  });

  @override
  State<BalanceCard> createState() => _BalanceCardState();
}

class _BalanceCardState extends State<BalanceCard> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  int _selectedCurrencyIndex = 0; // 0 = USD, 1 = IQD

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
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
    final isDark = theme.brightness == Brightness.dark;
    
    final balanceUSD = widget.incomeUSD - widget.expenseUSD - widget.salaryUSD;
    final balanceIQD = widget.incomeIQD - widget.expenseIQD - widget.salaryIQD;
    
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.paddingLarge),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    blurRadius: 40,
                    offset: const Offset(0, 20),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // العنوان ومحدد العملة
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'الرصيد الإجمالي',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // محدد العملة
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildCurrencyChip(
                              AppConstants.currencyUSD,
                              'دولار',
                              0,
                            ),
                            _buildCurrencyChip(
                              AppConstants.currencyIQD,
                              'دينار',
                              1,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: AppConstants.paddingLarge),
                  
                  // المبلغ الرئيسي
                  AnimatedSwitcher(
                    duration: AppConstants.animationDurationMedium,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: _selectedCurrencyIndex == 0
                        ? _buildMainBalance(balanceUSD, AppConstants.currencyUSD, true)
                        : _buildMainBalance(balanceIQD, AppConstants.currencyIQD, true),
                  ),
                  
                  const SizedBox(height: AppConstants.paddingLarge),
                  
                  // تفاصيل الدخل والمصروفات
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailItem(
                          'الدخل',
                          _selectedCurrencyIndex == 0 ? widget.incomeUSD : widget.incomeIQD,
                          _selectedCurrencyIndex == 0 ? AppConstants.currencyUSD : AppConstants.currencyIQD,
                          Icons.arrow_downward_rounded,
                          AppTheme.successGradient,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 50,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      Expanded(
                        child: _buildDetailItem(
                          'المصروفات',
                          _selectedCurrencyIndex == 0 ? widget.expenseUSD : widget.expenseIQD,
                          _selectedCurrencyIndex == 0 ? AppConstants.currencyUSD : AppConstants.currencyIQD,
                          Icons.arrow_upward_rounded,
                          AppTheme.errorGradient,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 50,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      Expanded(
                        child: _buildDetailItem(
                          'الرواتب',
                          _selectedCurrencyIndex == 0 ? widget.salaryUSD : widget.salaryIQD,
                          _selectedCurrencyIndex == 0 ? AppConstants.currencyUSD : AppConstants.currencyIQD,
                          Icons.payments_rounded,
                          AppTheme.warningGradient,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCurrencyChip(String currency, String label, int index) {
    final isSelected = _selectedCurrencyIndex == index;
    final theme = Theme.of(context);
    
    return GestureDetector(
      onTap: () => setState(() => _selectedCurrencyIndex = index),
      child: AnimatedContainer(
        duration: AppConstants.animationDurationShort,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(colors: [Colors.white, Colors.white.withOpacity(0.8)]) : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isSelected ? AppTheme.primaryColor : Colors.white,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildMainBalance(double balance, String currency, bool showSymbol) {
    final symbol = widget.currencyProvider.getCurrencySymbol(currency);
    final decimals = widget.currencyProvider.getCurrencyDecimals(currency);
    final formatter = NumberFormat('#,##0.${'0' * decimals}', 'ar');
    final formatted = formatter.format(balance.abs());
    final isPositive = balance >= 0;
    
    return Column(
      key: ValueKey(currency),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                '${isPositive ? '' : '-'}$formatted',
                style: theme.textTheme.displayLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppConstants.paddingSmall),
            if (showSymbol)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  symbol,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppConstants.paddingSmall),
        Row(
          children: [
            Icon(
              isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              size: 16,
              color: isPositive ? Colors.greenAccent : Colors.redAccent,
            ),
            const SizedBox(width: 4),
            Text(
              isPositive ? 'رصيد موجب' : 'رصيد سالب',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailItem(
    String label,
    double amount,
    String currency,
    IconData icon,
    LinearGradient gradient,
  ) {
    final theme = Theme.of(context);
    final symbol = widget.currencyProvider.getCurrencySymbol(currency);
    final decimals = widget.currencyProvider.getCurrencyDecimals(currency);
    final formatter = NumberFormat('#,##0.${'0' * decimals}', 'ar');
    final formatted = formatter.format(amount);
    
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: AppConstants.paddingSmall),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: Colors.white.withOpacity(0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$formatted $symbol',
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}