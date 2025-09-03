// lib/presentation/views/dashboard/enhanced_dashboard_view.dart - ENHANCED DASHBOARD
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_utils.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/services/reporting_service.dart';
import '../../../core/services/payment_service.dart';
import '../../../core/services/multi_currency_service.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../../widgets/specialized/dashboard_stats_card.dart';
import '../../widgets/specialized/chart_card.dart';
import '../../widgets/common/empty_state.dart';

class EnhancedDashboardView extends StatefulWidget {
  const EnhancedDashboardView({super.key});

  @override
  State<EnhancedDashboardView> createState() => _EnhancedDashboardViewState();
}

class _EnhancedDashboardViewState extends State<EnhancedDashboardView>
    with TickerProviderStateMixin {
  
  EnhancedDashboardStats? _dashboardStats;
  MultiCurrencySummary? _currencySummary;
  PaymentStats? _paymentStats;
  bool _isLoading = true;
  String? _error;
  
  // Date range selection
  DateTimeRange? _selectedDateRange;
  
  // Tab controller for different views
  late TabController _tabController;
  
  // Chart animation controllers
  late AnimationController _chartAnimationController;
  late Animation<double> _chartAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeAnimations();
    _loadDashboardData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _chartAnimationController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
    _chartAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _chartAnimation = CurvedAnimation(
      parent: _chartAnimationController,
      curve: Curves.easeInOut,
    );
  }

  Future<void> _loadDashboardData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Load dashboard statistics
      final stats = await ReportingService.generateDashboardStats(
        startDate: _selectedDateRange?.start,
        endDate: _selectedDateRange?.end,
      );

      // Load payment statistics
      final paymentStats = await PaymentService.getPaymentStatistics();

      // Load multi-currency summary
      final documents = await StorageService.getAllDocuments();
      final currencySummary = await MultiCurrencyService.getMultiCurrencySummary(
        _selectedDateRange != null 
            ? documents.where((doc) =>
                doc.date.isAfter(_selectedDateRange!.start.subtract(const Duration(days: 1))) &&
                doc.date.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)))
              ).toList()
            : documents,
      );

      setState(() {
        _dashboardStats = stats;
        _paymentStats = paymentStats;
        _currencySummary = currencySummary;
        _isLoading = false;
      });

      _chartAnimationController.forward();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Dashboard',
        showBackButton: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _selectDateRange,
            tooltip: 'Select Date Range',
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh),
                    SizedBox(width: 8),
                    Text('Refresh'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Export Report'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('Dashboard Settings'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Loading dashboard...',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondaryColor),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: EmptyState(
          icon: Icons.error_outline,
          title: 'Failed to load dashboard',
          subtitle: _error!,
          actionLabel: 'Try Again',
          onAction: _loadDashboardData,
        ),
      );
    }

    if (_dashboardStats == null) {
      return const Center(
        child: EmptyState(
          icon: Icons.dashboard,
          title: 'No Data Available',
          subtitle: 'Create some documents to see your dashboard analytics',
        ),
      );
    }

    return Column(
      children: [
        _buildDateRangeInfo(),
        _buildTabBar(),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(),
              _buildRevenueTab(),
              _buildPaymentsTab(),
              _buildCustomersTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateRangeInfo() {
    final range = _selectedDateRange;
    if (range == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Text(
          'All Time Data',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondaryColor,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        border: Border(bottom: BorderSide(color: AppColors.borderColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${AppDateUtils.formatDate(range.start)} - ${AppDateUtils.formatDate(range.end)}',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextButton(
            onPressed: _clearDateRange,
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.borderColor)),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primaryColor,
        unselectedLabelColor: AppColors.textSecondaryColor,
        indicatorColor: AppColors.primaryColor,
        tabs: const [
          Tab(icon: Icon(Icons.overview), text: 'Overview'),
          Tab(icon: Icon(Icons.trending_up), text: 'Revenue'),
          Tab(icon: Icon(Icons.payment), text: 'Payments'),
          Tab(icon: Icon(Icons.people), text: 'Customers'),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuickStats(),
            const SizedBox(height: 24),
            _buildRevenueOverviewChart(),
            const SizedBox(height: 24),
            _buildDocumentTypesChart(),
            const SizedBox(height: 24),
            if (_currencySummary != null && _currencySummary!.totalCurrencies > 1)
              _buildMultiCurrencyOverview(),
            const SizedBox(height: 24),
            _buildRecentActivity(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    final stats = _dashboardStats!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Stats',
          style: AppTextStyles.h3,
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.2,
          children: [
            DashboardStatsCard(
              title: 'Total Revenue',
              value: CurrencyUtils.formatAmount(stats.totalRevenue),
              icon: Icons.attach_money,
              color: AppColors.primaryColor,
              trend: stats.monthlyGrowth,
            ),
            DashboardStatsCard(
              title: 'Pending Amount',
              value: CurrencyUtils.formatAmount(stats.pendingAmount),
              icon: Icons.pending_actions,
              color: AppColors.warningColor,
            ),
            DashboardStatsCard(
              title: 'Collection Rate',
              value: '${stats.paymentRate.toStringAsFixed(1)}%',
              icon: Icons.account_balance,
              color: AppColors.successColor,
            ),
            DashboardStatsCard(
              title: 'Conversion Rate',
              value: '${stats.conversionRate.toStringAsFixed(1)}%',
              icon: Icons.transform,
              color: AppColors.infoColor,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRevenueOverviewChart() {
    final stats = _dashboardStats!;
    
    if (stats.revenueChart.isEmpty) {
      return const EmptyState(
        icon: Icons.show_chart,
        title: 'No Revenue Data',
        subtitle: 'Revenue chart will appear when you have documents',
      );
    }

    return ChartCard(
      title: 'Revenue Trend',
      subtitle: 'Last 6 months',
      child: SizedBox(
        height: 200,
        child: AnimatedBuilder(
          animation: _chartAnimation,
          builder: (context, child) {
            return LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: stats.totalRevenue / 5,
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          CurrencyUtils.formatCompactAmount(value),
                          style: AppTextStyles.caption,
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < stats.revenueChart.length) {
                          final data = stats.revenueChart[value.toInt()];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              AppDateUtils.formatMonth(data.date),
                              style: AppTextStyles.caption,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: stats.revenueChart.asMap().entries.map((entry) {
                      return FlSpot(
                        entry.key.toDouble(),
                        entry.value.amount * _chartAnimation.value,
                      );
                    }).toList(),
                    isCurved: true,
                    color: AppColors.primaryColor,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primaryColor.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDocumentTypesChart() {
    final stats = _dashboardStats!;
    
    if (stats.documentTypeChart.isEmpty) {
      return const EmptyState(
        icon: Icons.pie_chart,
        title: 'No Document Data',
        subtitle: 'Document breakdown will appear when you have documents',
      );
    }

    return ChartCard(
      title: 'Document Types',
      subtitle: 'Distribution by type',
      child: SizedBox(
        height: 200,
        child: AnimatedBuilder(
          animation: _chartAnimation,
          builder: (context, child) {
            return PieChart(
              PieChartData(
                sections: stats.documentTypeChart.asMap().entries.map((entry) {
                  final index = entry.key;
                  final data = entry.value;
                  final colors = [
                    AppColors.primaryColor,
                    AppColors.successColor,
                    AppColors.warningColor,
                    AppColors.infoColor,
                    AppColors.errorColor,
                  ];
                  
                  return PieChartSectionData(
                    color: colors[index % colors.length],
                    value: data.count.toDouble() * _chartAnimation.value,
                    title: '${data.type}\n${data.count}',
                    radius: 60,
                    titleStyle: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMultiCurrencyOverview() {
    final currencySummary = _currencySummary!;
    
    return ChartCard(
      title: 'Multi-Currency Overview',
      subtitle: '${currencySummary.totalCurrencies} currencies in use',
      child: Column(
        children: [
          ...currencySummary.currencyTotals.take(5).map((total) =>
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${total.currency} (${total.symbol})',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${total.symbol}${total.totalAmount.toStringAsFixed(2)}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${total.documentCount} docs',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (currencySummary.totalCurrencies > 5) ...[
            const SizedBox(height: 8),
            Text(
              '+${currencySummary.totalCurrencies - 5} more currencies',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondaryColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return ChartCard(
      title: 'Recent Activity',
      subtitle: 'Latest updates',
      child: Column(
        children: [
          _buildActivityItem(
            icon: Icons.note_add,
            title: 'New Quote Created',
            subtitle: 'QUO-001 for Apple Inc.',
            time: '2 hours ago',
            color: AppColors.successColor,
          ),
          _buildActivityItem(
            icon: Icons.payment,
            title: 'Payment Received',
            subtitle: '\$5,000 for Invoice INV-001',
            time: '4 hours ago',
            color: AppColors.primaryColor,
          ),
          _buildActivityItem(
            icon: Icons.email,
            title: 'Invoice Sent',
            subtitle: 'INV-002 sent to Microsoft Corp',
            time: '1 day ago',
            color: AppColors.infoColor,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueTab() {
    // Implementation for detailed revenue analytics
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRevenueMetrics(),
          const SizedBox(height: 24),
          _buildQuarterlyTrends(),
          const SizedBox(height: 24),
          _buildTopCustomersByRevenue(),
        ],
      ),
    );
  }

  Widget _buildPaymentsTab() {
    if (_paymentStats == null) {
      return const EmptyState(
        icon: Icons.payment,
        title: 'No Payment Data',
        subtitle: 'Payment analytics will appear when you have invoices',
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPaymentMetrics(),
          const SizedBox(height: 24),
          _buildPaymentStatusChart(),
          const SizedBox(height: 24),
          _buildOverdueInvoices(),
        ],
      ),
    );
  }

  Widget _buildCustomersTab() {
    final stats = _dashboardStats!;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCustomerMetrics(),
          const SizedBox(height: 24),
          _buildTopCustomers(),
          const SizedBox(height: 24),
          _buildCustomerActivity(),
        ],
      ),
    );
  }

  Widget _buildRevenueMetrics() {
    final stats = _dashboardStats!;
    
    return ChartCard(
      title: 'Revenue Metrics',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'Total Revenue',
                  CurrencyUtils.formatAmount(stats.totalRevenue),
                  Icons.monetization_on,
                  AppColors.primaryColor,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  'Average Quote',
                  CurrencyUtils.formatAmount(stats.averageQuoteValue),
                  Icons.request_quote,
                  AppColors.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'Average Invoice',
                  CurrencyUtils.formatAmount(stats.averageInvoiceValue),
                  Icons.receipt,
                  AppColors.warningColor,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  'Monthly Growth',
                  '${stats.monthlyGrowth.toStringAsFixed(1)}%',
                  Icons.trending_up,
                  stats.monthlyGrowth >= 0 ? AppColors.successColor : AppColors.errorColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMetrics() {
    final stats = _paymentStats!;
    
    return ChartCard(
      title: 'Payment Metrics',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'Total Outstanding',
                  CurrencyUtils.formatAmount(stats.totalOutstanding),
                  Icons.account_balance_wallet,
                  AppColors.warningColor,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  'Overdue Amount',
                  CurrencyUtils.formatAmount(stats.totalOverdue),
                  Icons.warning,
                  AppColors.errorColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'Collection Rate',
                  '${stats.paymentRate.toStringAsFixed(1)}%',
                  Icons.check_circle,
                  AppColors.successColor,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  'Avg Payment Time',
                  stats.averagePaymentTimeText,
                  Icons.schedule,
                  AppColors.infoColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerMetrics() {
    final stats = _dashboardStats!;
    final activity = stats.customerActivity;
    
    return ChartCard(
      title: 'Customer Metrics',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'Total Customers',
                  '${activity.totalCustomers}',
                  Icons.people,
                  AppColors.primaryColor,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  'Active Customers',
                  '${activity.activeCustomers}',
                  Icons.people_outline,
                  AppColors.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  'New This Month',
                  '${activity.newCustomers}',
                  Icons.person_add,
                  AppColors.infoColor,
                ),
              ),
              Expanded(
                child: _buildMetricItem(
                  'Retention Rate',
                  '${activity.customerRetentionRate.toStringAsFixed(1)}%',
                  Icons.loyalty,
                  AppColors.warningColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.h4.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondaryColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuarterlyTrends() {
    final stats = _dashboardStats!;
    
    if (stats.quarterlyTrends.isEmpty) {
      return const EmptyState(
        icon: Icons.timeline,
        title: 'No Quarterly Data',
        subtitle: 'Quarterly trends will appear with more data',
      );
    }

    return ChartCard(
      title: 'Quarterly Trends',
      child: Column(
        children: stats.quarterlyTrends.map((trend) => 
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  trend.quarter,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyUtils.formatAmount(trend.revenue),
                      style: AppTextStyles.bodyMedium,
                    ),
                    Text(
                      '${trend.documents} docs',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ).toList(),
      ),
    );
  }

  Widget _buildTopCustomers() {
    final stats = _dashboardStats!;
    
    if (stats.topCustomers.isEmpty) {
      return const EmptyState(
        icon: Icons.star,
        title: 'No Customer Data',
        subtitle: 'Top customers will appear when you have documents',
      );
    }

    return ChartCard(
      title: 'Top Customers',
      subtitle: 'By revenue',
      child: Column(
        children: stats.topCustomers.map((customer) => 
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primaryColor,
                  radius: 16,
                  child: Text(
                    customer.name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${customer.documentCount} documents',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  CurrencyUtils.formatAmount(customer.revenue),
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ).toList(),
      ),
    );
  }

  Widget _buildPaymentStatusChart() {
    final stats = _dashboardStats!;
    
    if (stats.paymentStatusChart.isEmpty) {
      return const EmptyState(
        icon: Icons.donut_small,
        title: 'No Payment Status Data',
        subtitle: 'Payment status breakdown will appear with invoices',
      );
    }

    return ChartCard(
      title: 'Payment Status Breakdown',
      child: SizedBox(
        height: 200,
        child: PieChart(
          PieChartData(
            sections: stats.paymentStatusChart.map((data) {
              Color color;
              switch (data.status.toLowerCase()) {
                case 'paid':
                  color = AppColors.successColor;
                  break;
                case 'pending':
                  color = AppColors.warningColor;
                  break;
                case 'overdue':
                  color = AppColors.errorColor;
                  break;
                default:
                  color = AppColors.infoColor;
              }
              
              return PieChartSectionData(
                color: color,
                value: data.count.toDouble(),
                title: '${data.status}\n${data.count}',
                radius: 60,
                titleStyle: AppTextStyles.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList(),
            sectionsSpace: 2,
            centerSpaceRadius: 40,
          ),
        ),
      ),
    );
  }

  Widget _buildOverdueInvoices() {
    final stats = _dashboardStats!;
    
    if (stats.overdueInvoices.isEmpty) {
      return ChartCard(
        title: 'Overdue Invoices',
        child: const EmptyState(
          icon: Icons.check_circle,
          title: 'No Overdue Invoices',
          subtitle: 'Great job keeping up with payments!',
        ),
      );
    }

    return ChartCard(
      title: 'Overdue Invoices',
      subtitle: '${stats.overdueInvoices.length} invoices need attention',
      child: Column(
        children: stats.overdueInvoices.take(5).map((invoice) => 
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.errorColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        invoice.formattedNumber,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Due: ${AppDateUtils.formatDate(invoice.dueDate!)}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.errorColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  CurrencyUtils.formatAmount(invoice.remainingAmount, invoice.currencySymbol),
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.errorColor,
                  ),
                ),
              ],
            ),
          ),
        ).toList(),
      ),
    );
  }

  Widget _buildTopCustomersByRevenue() {
    return _buildTopCustomers(); // Reuse the same widget
  }

  Widget _buildCustomerActivity() {
    // Implementation for customer activity metrics
    return _buildCustomerMetrics(); // Reuse for now
  }

  // Event handlers
  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
      });
      await _loadDashboardData();
    }
  }

  void _clearDateRange() {
    setState(() {
      _selectedDateRange = null;
    });
    _loadDashboardData();
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'refresh':
        _loadDashboardData();
        break;
      case 'export':
        _exportReport();
        break;
      case 'settings':
        _showDashboardSettings();
        break;
    }
  }

  Future<void> _exportReport() async {
    // Implementation for exporting dashboard report
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Export functionality coming soon!'),
      ),
    );
  }

  void _showDashboardSettings() {
    // Implementation for dashboard settings
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dashboard settings coming soon!'),
      ),
    );
  }
}

