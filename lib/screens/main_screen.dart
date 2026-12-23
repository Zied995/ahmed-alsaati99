// الشاشة الرئيسية
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/currency_provider.dart';
import '../models/transaction.dart';
import '../utils/app_router.dart';
import '../utils/constants.dart';
import '../widgets/balance_card.dart';
import '../widgets/transaction_list_item.dart';
import '../widgets/quick_action_button.dart';
import '../widgets/statistics_card.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;
  int _selectedIndex = 0;
  
  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      icon: Icons.dashboard_rounded,
      activeIcon: Icons.dashboard_rounded,
      label: 'الرئيسية',
    ),
    NavigationItem(
      icon: Icons.receipt_long_rounded,
      activeIcon: Icons.receipt_long_rounded,
      label: 'المعاملات',
    ),
    NavigationItem(
      icon: Icons.analytics_rounded,
      activeIcon: Icons.analytics_rounded,
      label: 'التقارير',
    ),
    NavigationItem(
      icon: Icons.payroll_rounded,
      activeIcon: Icons.payroll_rounded,
      label: 'الرواتب',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = CurvedAnimation(parent: _fabController, curve: Curves.easeInOut);
    _fabController.forward();
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    
    // التنقل بناءً على الفهرس
    switch (index) {
      case 0:
        // الرئيسية - بالفعل هنا
        break;
      case 1:
        Navigator.of(context).pushNamed(AppRouter.reportsRoute);
        break;
      case 2:
        Navigator.of(context).pushNamed(AppRouter.reportsRoute);
        break;
      case 3:
        Navigator.of(context).pushNamed(AppRouter.salarySheetRoute);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transactionProvider = context.watch<TransactionProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final currencyProvider = context.watch<CurrencyProvider>();
    
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // شريط التطبيق المخصص
            SliverAppBar(
              expandedHeight: 80,
              floating: true,
              pinned: false,
              snap: true,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(
                  left: AppConstants.paddingLarge,
                  right: AppConstants.paddingLarge,
                  bottom: 16,
                ),
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppConstants.appNameShort,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      children: [
                        // زر الإعدادات
                        IconButton(
                          icon: const Icon(Icons.settings_rounded, size: 26),
                          onPressed: () => Navigator.of(context).pushNamed(AppRouter.settingsRoute),
                          tooltip: 'الإعدادات',
                        ),
                        // زر النسخ الاحتياطي
                        IconButton(
                          icon: const Icon(Icons.cloud_upload_rounded, size: 26),
                          onPressed: () => Navigator.of(context).pushNamed(AppRouter.backupRoute),
                          tooltip: 'النسخ الاحتياطي',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // المحتوى الرئيسي
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // بطاقات الرصيد
                    _buildBalanceSection(context, transactionProvider, currencyProvider),
                    
                    const SizedBox(height: AppConstants.paddingLarge),
                    
                    // إجراءات سريعة
                    _buildQuickActions(context),
                    
                    const SizedBox(height: AppConstants.paddingLarge),
                    
                    // آخر المعاملات
                    _buildRecentTransactions(context, transactionProvider, currencyProvider),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      
      // زر الإجراء العائم
      floatingActionButton: ScaleTransition(
        scale: _fabAnimation,
        child: FloatingActionButton.extended(
          onPressed: () => _showAddTransactionBottomSheet(context),
          icon: const Icon(Icons.add_rounded, size: 24),
          label: Text(
            'معاملة جديدة',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onPrimary,
            ),
          ),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
          ),
        ),
      ),
      
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      
      // شريط التنقل السفلي
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onItemTapped,
          height: 70,
          backgroundColor: theme.colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          indicatorColor: theme.colorScheme.primary.withOpacity(0.15),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          animationDuration: AppConstants.animationDurationShort,
          destinations: _navigationItems.map((item) => NavigationDestination(
            icon: Icon(item.icon, size: 24),
            selectedIcon: Icon(item.activeIcon, size: 24, color: theme.colorScheme.primary),
            label: item.label,
            tooltip: item.label,
          )).toList(),
        ),
      ),
    );
  }

  // قسم الرصيد
  Widget _buildBalanceSection(
    BuildContext context,
    TransactionProvider transactionProvider,
    CurrencyProvider currencyProvider,
  ) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // بطاقة الرصيد الإجمالي
        BalanceCard(
          incomeUSD: transactionProvider.totalIncomeUSD,
          expenseUSD: transactionProvider.totalExpenseUSD,
          salaryUSD: transactionProvider.totalSalaryUSD,
          incomeIQD: transactionProvider.totalIncomeIQD,
          expenseIQD: transactionProvider.totalExpenseIQD,
          salaryIQD: transactionProvider.totalSalaryIQD,
          currencyProvider: currencyProvider,
        ),
        
        const SizedBox(height: AppConstants.paddingMedium),
        
        // بطاقات الإحصائيات
        Row(
          children: [
            Expanded(
              child: StatisticsCard(
                title: 'إجمالي الداخل',
                value: transactionProvider.totalIncomeUSD,
                currency: AppConstants.currencyUSD,
                currencyProvider: currencyProvider,
                icon: Icons.arrow_downward_rounded,
                gradient: AppTheme.successGradient,
                trend: '+12%',
                isPositive: true,
              ),
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: StatisticsCard(
                title: 'إجمالي الخارج',
                value: transactionProvider.totalExpenseUSD + transactionProvider.totalSalaryUSD,
                currency: AppConstants.currencyUSD,
                currencyProvider: currencyProvider,
                icon: Icons.arrow_upward_rounded,
                gradient: AppTheme.errorGradient,
                trend: '+5%',
                isPositive: false,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: AppConstants.paddingMedium),
        
        Row(
          children: [
            Expanded(
              child: StatisticsCard(
                title: 'الرصيد (دولار)',
                value: transactionProvider.balanceUSD,
                currency: AppConstants.currencyUSD,
                currencyProvider: currencyProvider,
                icon: Icons.account_balance_wallet_rounded,
                gradient: transactionProvider.balanceUSD >= 0 
                    ? AppTheme.successGradient 
                    : AppTheme.errorGradient,
              ),
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: StatisticsCard(
                title: 'الرصيد (دينار)',
                value: transactionProvider.balanceIQD,
                currency: AppConstants.currencyIQD,
                currencyProvider: currencyProvider,
                icon: Icons.currency_exchange_rounded,
                gradient: transactionProvider.balanceIQD >= 0 
                    ? AppTheme.successGradient 
                    : AppTheme.errorGradient,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // الإجراءات السريعة
  Widget _buildQuickActions(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إجراءات سريعة',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppConstants.paddingMedium),
        Row(
          children: [
            Expanded(
              child: QuickActionButton(
                icon: Icons.add_circle_outline_rounded,
                label: 'إضافة دخل',
                gradient: AppTheme.successGradient,
                onTap: () => _showAddTransactionBottomSheet(context, initialType: AppConstants.transactionTypeIncome),
              ),
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: QuickActionButton(
                icon: Icons.remove_circle_outline_rounded,
                label: 'إضافة مصروف',
                gradient: AppTheme.errorGradient,
                onTap: () => _showAddTransactionBottomSheet(context, initialType: AppConstants.transactionTypeExpense),
              ),
            ),
            const SizedBox(width: AppConstants.paddingMedium),
            Expanded(
              child: QuickActionButton(
                icon: Icons.payments_rounded,
                label: 'تسجيل راتب',
                gradient: AppTheme.warningGradient,
                onTap: () => _showAddTransactionBottomSheet(context, initialType: AppConstants.transactionTypeSalary),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // آخر المعاملات
  Widget _buildRecentTransactions(
    BuildContext context,
    TransactionProvider transactionProvider,
    CurrencyProvider currencyProvider,
  ) {
    final theme = Theme.of(context);
    final recentTransactions = transactionProvider.filteredTransactions.take(5).toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'آخر المعاملات',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton.icon(
              onPressed: () => Navigator.of(context).pushNamed(AppRouter.reportsRoute),
              icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              label: const Text('الكل'),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.paddingSmall),
        
        if (recentTransactions.isEmpty)
          _buildEmptyState(context)
        else
          ...recentTransactions.map((transaction) => 
            TransactionListItem(
              transaction: transaction,
              currencyProvider: currencyProvider,
              onTap: () => Navigator.of(context).pushNamed(
                AppRouter.transactionDetailRoute,
                arguments: {'transactionId': transaction.id},
              ),
            ),
          ),
      ],
    );
  }

  // حالة فارغة
  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingXLarge),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_rounded,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.paddingMedium),
          Text(
            'لا توجد معاملات بعد',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.paddingSmall),
          Text(
            'ابدأ بإضافة أول معاملة لك',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.paddingLarge),
          FilledButton.icon(
            onPressed: () => _showAddTransactionBottomSheet(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('إضافة معاملة'),
          ),
        ],
      ),
    );
  }

  // عرض ورقة إضافة معاملة
  void _showAddTransactionBottomSheet(BuildContext context, {String? initialType}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppConstants.borderRadiusXLarge),
            ),
          ),
          child: AddTransactionScreen(
            initialType: initialType,
          ),
        ),
      ),
    );
  }
}

class NavigationItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  NavigationItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}