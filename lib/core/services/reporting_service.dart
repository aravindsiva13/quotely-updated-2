// lib/core/services/reporting_service.dart - ENHANCED REPORTING WITH ANALYTICS
import 'dart:convert';
import 'dart:math' as math;
import '../../data/models/document.dart';
import '../../data/models/customer.dart';
import '../../data/models/dashboard_stats.dart';
import 'storage_service.dart';
import 'payment_service.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';

class ReportingService {
  /// Generate comprehensive dashboard statistics
  static Future<EnhancedDashboardStats> generateDashboardStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final now = DateTime.now();
      final start = startDate ?? DateTime(now.year, now.month, 1);
      final end = endDate ?? now;

      final documents = await StorageService.getAllDocuments();
      final customers = await StorageService.getAllCustomers();
      
      // Filter documents by date range
      final filteredDocs = documents.where((doc) =>
        doc.date.isAfter(start.subtract(const Duration(days: 1))) &&
        doc.date.isBefore(end.add(const Duration(days: 1)))
      ).toList();

      return EnhancedDashboardStats(
        // Basic metrics
        totalRevenue: _calculateTotalRevenue(filteredDocs),
        totalQuotes: _countDocumentsByType(filteredDocs, 'quote'),
        totalInvoices: _countDocumentsByType(filteredDocs, 'invoice'),
        totalCustomers: customers.length,
        
        // Payment metrics
        pendingAmount: _calculatePendingAmount(filteredDocs),
        overduAmount: _calculateOverdueAmount(filteredDocs),
        paidAmount: _calculatePaidAmount(filteredDocs),
        
        // Performance metrics
        conversionRate: _calculateConversionRate(filteredDocs),
        averageQuoteValue: _calculateAverageQuoteValue(filteredDocs),
        averageInvoiceValue: _calculateAverageInvoiceValue(filteredDocs),
        paymentRate: await _calculatePaymentRate(filteredDocs),
        
        // Trend data
        revenueChart: await _generateRevenueChart(start, end),
        documentTypeChart: _generateDocumentTypeChart(filteredDocs),
        paymentStatusChart: _generatePaymentStatusChart(filteredDocs),
        customerChart: _generateTopCustomersChart(filteredDocs, customers),
        
        // Time-based analytics
        monthlyGrowth: await _calculateMonthlyGrowth(end),
        quarterlyTrends: await _generateQuarterlyTrends(end),
        
        // Customer insights
        topCustomers: await _getTopCustomers(5),
        customerActivity: await _getCustomerActivityMetrics(),
        
        // Document insights
        documentStatusBreakdown: _getDocumentStatusBreakdown(filteredDocs),
        overdueInvoices: _getOverdueInvoices(filteredDocs),
        
        // Date range
        periodStart: start,
        periodEnd: end,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to generate dashboard stats: $e');
    }
  }

  /// Generate detailed business report
  static Future<BusinessReport> generateBusinessReport({
    required DateTime startDate,
    required DateTime endDate,
    String? customerId,
  }) async {
    try {
      final documents = customerId != null
          ? await StorageService.getDocumentsByCustomer(customerId)
          : await StorageService.getAllDocuments();
      
      // Filter by date range
      final filteredDocs = documents.where((doc) =>
        doc.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
        doc.date.isBefore(endDate.add(const Duration(days: 1)))
      ).toList();

      final customers = await StorageService.getAllCustomers();
      final paymentStats = await PaymentService.getPaymentStatistics();

      return BusinessReport(
        // Report metadata
        reportType: customerId != null ? 'Customer Report' : 'Business Report',
        periodStart: startDate,
        periodEnd: endDate,
        generatedAt: DateTime.now(),
        customerId: customerId,
        
        // Financial summary
        totalRevenue: _calculateTotalRevenue(filteredDocs),
        totalQuotes: _countDocumentsByType(filteredDocs, 'quote'),
        totalInvoices: _countDocumentsByType(filteredDocs, 'invoice'),
        totalPaid: _calculatePaidAmount(filteredDocs),
        totalPending: _calculatePendingAmount(filteredDocs),
        totalOverdue: _calculateOverdueAmount(filteredDocs),
        
        // Performance metrics
        conversionRate: _calculateConversionRate(filteredDocs),
        averageQuoteValue: _calculateAverageQuoteValue(filteredDocs),
        averageInvoiceValue: _calculateAverageInvoiceValue(filteredDocs),
        collectionEfficiency: paymentStats.collectionEfficiency,
        
        // Detailed breakdowns
        revenueByMonth: await _generateMonthlyRevenue(startDate, endDate),
        documentsByStatus: _getDocumentStatusBreakdown(filteredDocs),
        paymentsByMethod: await _getPaymentsByMethod(filteredDocs),
        topItems: await _getTopSellingItems(filteredDocs),
        
        // Customer analysis (if not customer-specific report)
        customerMetrics: customerId == null ? await _getCustomerMetrics(filteredDocs) : null,
        
        // Document lists
        highValueDocuments: _getHighValueDocuments(filteredDocs, 10),
        overdueDocuments: _getOverdueInvoices(filteredDocs),
        recentDocuments: _getRecentDocuments(filteredDocs, 20),
      );
    } catch (e) {
      throw Exception('Failed to generate business report: $e');
    }
  }

  /// Generate sales performance report
  static Future<SalesReport> generateSalesReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final documents = await StorageService.getAllDocuments();
      final filteredDocs = documents.where((doc) =>
        doc.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
        doc.date.isBefore(endDate.add(const Duration(days: 1)))
      ).toList();

      final quotes = filteredDocs.where((doc) => doc.type.toLowerCase() == 'quote').toList();
      final invoices = filteredDocs.where((doc) => doc.type.toLowerCase() == 'invoice').toList();
      
      return SalesReport(
        periodStart: startDate,
        periodEnd: endDate,
        generatedAt: DateTime.now(),
        
        // Quote metrics
        totalQuotes: quotes.length,
        quotesValue: quotes.fold(0.0, (sum, doc) => sum + doc.total),
        acceptedQuotes: quotes.where((doc) => doc.status.toLowerCase() == 'accepted').length,
        rejectedQuotes: quotes.where((doc) => doc.status.toLowerCase() == 'rejected').length,
        pendingQuotes: quotes.where((doc) => doc.status.toLowerCase() == 'sent').length,
        
        // Invoice metrics
        totalInvoices: invoices.length,
        invoicesValue: invoices.fold(0.0, (sum, doc) => sum + doc.total),
        paidInvoices: invoices.where((doc) => doc.paymentStatus == PaymentStatus.paid).length,
        overdueInvoices: invoices.where((doc) => doc.isOverdue).length,
        
        // Performance metrics
        conversionRate: _calculateConversionRate(filteredDocs),
        averageDealSize: _calculateAverageDealSize(filteredDocs),
        salesVelocity: await _calculateSalesVelocity(filteredDocs),
        
        // Trend analysis
        dailySales: await _generateDailySales(startDate, endDate),
        weeklySales: await _generateWeeklySales(startDate, endDate),
        
        // Product/service analysis
        topItems: await _getTopSellingItems(filteredDocs),
        categoryBreakdown: await _getCategoryBreakdown(filteredDocs),
        
        // Customer insights
        topCustomersByRevenue: await _getTopCustomersByRevenue(filteredDocs, 10),
        newCustomers: await _getNewCustomers(startDate, endDate),
      );
    } catch (e) {
      throw Exception('Failed to generate sales report: $e');
    }
  }

  /// Helper methods for calculations

  static double _calculateTotalRevenue(List<Document> documents) {
    return documents.fold(0.0, (sum, doc) => sum + doc.total);
  }

  static int _countDocumentsByType(List<Document> documents, String type) {
    return documents.where((doc) => doc.type.toLowerCase() == type.toLowerCase()).length;
  }

  static double _calculatePendingAmount(List<Document> documents) {
    return documents
        .where((doc) => doc.type.toLowerCase() == 'invoice' && doc.paymentStatus != PaymentStatus.paid)
        .fold(0.0, (sum, doc) => sum + doc.remainingAmount);
  }

  static double _calculateOverdueAmount(List<Document> documents) {
    return documents
        .where((doc) => doc.isOverdue)
        .fold(0.0, (sum, doc) => sum + doc.remainingAmount);
  }

  static double _calculatePaidAmount(List<Document> documents) {
    return documents
        .where((doc) => doc.type.toLowerCase() == 'invoice')
        .fold(0.0, (sum, doc) => sum + doc.paidAmount);
  }

  static double _calculateConversionRate(List<Document> documents) {
    final quotes = documents.where((doc) => doc.type.toLowerCase() == 'quote').toList();
    if (quotes.isEmpty) return 0.0;
    
    final acceptedQuotes = quotes.where((doc) => doc.status.toLowerCase() == 'accepted').length;
    return (acceptedQuotes / quotes.length) * 100;
  }

  static double _calculateAverageQuoteValue(List<Document> documents) {
    final quotes = documents.where((doc) => doc.type.toLowerCase() == 'quote').toList();
    if (quotes.isEmpty) return 0.0;
    
    final totalValue = quotes.fold(0.0, (sum, doc) => sum + doc.total);
    return totalValue / quotes.length;
  }

  static double _calculateAverageInvoiceValue(List<Document> documents) {
    final invoices = documents.where((doc) => doc.type.toLowerCase() == 'invoice').toList();
    if (invoices.isEmpty) return 0.0;
    
    final totalValue = invoices.fold(0.0, (sum, doc) => sum + doc.total);
    return totalValue / invoices.length;
  }

  static Future<double> _calculatePaymentRate(List<Document> documents) async {
    final invoices = documents.where((doc) => doc.type.toLowerCase() == 'invoice').toList();
    if (invoices.isEmpty) return 0.0;
    
    final paidInvoices = invoices.where((doc) => doc.paymentStatus == PaymentStatus.paid).length;
    return (paidInvoices / invoices.length) * 100;
  }

  static double _calculateAverageDealSize(List<Document> documents) {
    if (documents.isEmpty) return 0.0;
    
    final totalValue = documents.fold(0.0, (sum, doc) => sum + doc.total);
    return totalValue / documents.length;
  }

  static Future<double> _calculateSalesVelocity(List<Document> documents) async {
    // Calculate average time from quote to invoice (in days)
    final quotes = documents.where((doc) => doc.type.toLowerCase() == 'quote').toList();
    if (quotes.isEmpty) return 0.0;
    
    double totalDays = 0;
    int validConversions = 0;
    
    for (final quote in quotes) {
      // Find corresponding invoice (simplified - in real app you'd have proper linking)
      final invoice = documents.firstWhere(
        (doc) => doc.type.toLowerCase() == 'invoice' && 
                doc.customerId == quote.customerId &&
                doc.date.isAfter(quote.date),
        orElse: () => Document(
          id: '', type: '', number: '', customerId: '', date: DateTime.now(),
          status: '', currency: '', currencySymbol: '', subtotal: 0,
          taxAmount: 0, total: 0, createdAt: DateTime.now(),
        ),
      );
      
      if (invoice.id.isNotEmpty) {
        totalDays += invoice.date.difference(quote.date).inDays;
        validConversions++;
      }
    }
    
    return validConversions > 0 ? totalDays / validConversions : 0.0;
  }

  /// Chart generation methods

  static Future<List<ChartData>> _generateRevenueChart(DateTime start, DateTime end) async {
    final documents = await StorageService.getAllDocuments();
    final chartData = <ChartData>[];
    
    // Group documents by month
    final monthlyRevenue = <String, double>{};
    
    for (final doc in documents) {
      if (doc.date.isAfter(start.subtract(const Duration(days: 1))) &&
          doc.date.isBefore(end.add(const Duration(days: 1)))) {
        final monthKey = '${doc.date.year}-${doc.date.month.toString().padLeft(2, '0')}';
        monthlyRevenue[monthKey] = (monthlyRevenue[monthKey] ?? 0) + doc.total;
      }
    }
    
    // Convert to chart data
    final sortedKeys = monthlyRevenue.keys.toList()..sort();
    for (final key in sortedKeys) {
      final parts = key.split('-');
      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      
      chartData.add(ChartData(
        date: DateTime(year, month),
        amount: monthlyRevenue[key]!,
        period: '${AppDateUtils.getMonthName(month)} $year',
      ));
    }
    
    return chartData;
  }

  static List<DocumentTypeData> _generateDocumentTypeChart(List<Document> documents) {
    final typeCount = <String, int>{};
    
    for (final doc in documents) {
      typeCount[doc.type] = (typeCount[doc.type] ?? 0) + 1;
    }
    
    final total = documents.length;
    return typeCount.entries.map((entry) => DocumentTypeData(
      type: entry.key,
      count: entry.value,
      percentage: total > 0 ? (entry.value / total) * 100 : 0,
    )).toList();
  }

  static List<StatusData> _generatePaymentStatusChart(List<Document> documents) {
    final invoices = documents.where((doc) => doc.type.toLowerCase() == 'invoice').toList();
    final statusCount = <String, int>{};
    
    for (final invoice in invoices) {
      statusCount[invoice.paymentStatus.displayName] = 
          (statusCount[invoice.paymentStatus.displayName] ?? 0) + 1;
    }
    
    final total = invoices.length;
    return statusCount.entries.map((entry) => StatusData(
      status: entry.key,
      count: entry.value,
      percentage: total > 0 ? (entry.value / total) * 100 : 0,
    )).toList();
  }

  static Future<List<CustomerData>> _generateTopCustomersChart(
    List<Document> documents, 
    List<Customer> customers
  ) async {
    final customerRevenue = <String, double>{};
    
    for (final doc in documents) {
      customerRevenue[doc.customerId] = 
          (customerRevenue[doc.customerId] ?? 0) + doc.total;
    }
    
    // Sort by revenue and take top 10
    final sortedEntries = customerRevenue.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedEntries.take(10).map((entry) {
      final customer = customers.firstWhere(
        (c) => c.id == entry.key,
        orElse: () => Customer(id: entry.key, name: 'Unknown', createdAt: DateTime.now()),
      );
      
      return CustomerData(
        name: customer.name,
        revenue: entry.value,
        percentage: 0, // Calculate if needed
      );
    }).toList();
  }

  // Additional helper methods...

  static Future<double> _calculateMonthlyGrowth(DateTime currentDate) async {
    final documents = await StorageService.getAllDocuments();
    
    final currentMonth = DateTime(currentDate.year, currentDate.month);
    final previousMonth = DateTime(currentDate.year, currentDate.month - 1);
    
    final currentRevenue = documents
        .where((doc) => doc.date.year == currentMonth.year && 
                      doc.date.month == currentMonth.month)
        .fold(0.0, (sum, doc) => sum + doc.total);
    
    final previousRevenue = documents
        .where((doc) => doc.date.year == previousMonth.year && 
                      doc.date.month == previousMonth.month)
        .fold(0.0, (sum, doc) => sum + doc.total);
    
    if (previousRevenue == 0) return 0.0;
    return ((currentRevenue - previousRevenue) / previousRevenue) * 100;
  }

  static Future<List<QuarterlyTrend>> _generateQuarterlyTrends(DateTime endDate) async {
    final documents = await StorageService.getAllDocuments();
    final trends = <QuarterlyTrend>[];
    
    for (int i = 3; i >= 0; i--) {
      final quarterStart = DateTime(endDate.year, endDate.month - (i * 3), 1);
      final quarterEnd = DateTime(endDate.year, endDate.month - (i * 3) + 2, 
          DateTime(endDate.year, endDate.month - (i * 3) + 3, 0).day);
      
      final quarterDocs = documents.where((doc) =>
        doc.date.isAfter(quarterStart.subtract(const Duration(days: 1))) &&
        doc.date.isBefore(quarterEnd.add(const Duration(days: 1)))
      ).toList();
      
      trends.add(QuarterlyTrend(
        quarter: 'Q${((endDate.month - (i * 3) - 1) ~/ 3) + 1} ${quarterStart.year}',
        revenue: quarterDocs.fold(0.0, (sum, doc) => sum + doc.total),
        documents: quarterDocs.length,
        averageValue: quarterDocs.isNotEmpty 
            ? quarterDocs.fold(0.0, (sum, doc) => sum + doc.total) / quarterDocs.length
            : 0.0,
      ));
    }
    
    return trends;
  }

  // Continue with remaining helper methods...
  static Future<List<TopCustomer>> _getTopCustomers(int limit) async {
    final documents = await StorageService.getAllDocuments();
    final customers = await StorageService.getAllCustomers();
    final customerRevenue = <String, double>{};
    
    for (final doc in documents) {
      customerRevenue[doc.customerId] = 
          (customerRevenue[doc.customerId] ?? 0) + doc.total;
    }
    
    final sortedEntries = customerRevenue.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedEntries.take(limit).map((entry) {
      final customer = customers.firstWhere(
        (c) => c.id == entry.key,
        orElse: () => Customer(id: entry.key, name: 'Unknown', createdAt: DateTime.now()),
      );
      
      return TopCustomer(
        id: customer.id,
        name: customer.name,
        revenue: entry.value,
        documentCount: documents.where((doc) => doc.customerId == customer.id).length,
        lastTransaction: documents
            .where((doc) => doc.customerId == customer.id)
            .map((doc) => doc.date)
            .reduce((a, b) => a.isAfter(b) ? a : b),
      );
    }).toList();
  }

  static Future<CustomerActivityMetrics> _getCustomerActivityMetrics() async {
    final customers = await StorageService.getAllCustomers();
    final documents = await StorageService.getAllDocuments();
    final now = DateTime.now();
    
    final activeCustomers = customers.where((customer) {
      final hasRecentActivity = documents.any((doc) =>
        doc.customerId == customer.id &&
        doc.date.isAfter(now.subtract(const Duration(days: 90)))
      );
      return hasRecentActivity;
    }).length;
    
    final newCustomers = customers.where((customer) =>
      customer.createdAt.isAfter(now.subtract(const Duration(days: 30)))
    ).length;
    
    return CustomerActivityMetrics(
      totalCustomers: customers.length,
      activeCustomers: activeCustomers,
      newCustomers: newCustomers,
      customerRetentionRate: customers.isNotEmpty 
          ? (activeCustomers / customers.length) * 100 
          : 0.0,
    );
  }

  static Map<String, int> _getDocumentStatusBreakdown(List<Document> documents) {
    final statusCount = <String, int>{};
    
    for (final doc in documents) {
      statusCount[doc.status] = (statusCount[doc.status] ?? 0) + 1;
    }
    
    return statusCount;
  }

  static List<Document> _getOverdueInvoices(List<Document> documents) {
    return documents.where((doc) => doc.isOverdue).toList()
      ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
  }

  static List<Document> _getHighValueDocuments(List<Document> documents, int limit) {
    final sortedDocs = [...documents]
      ..sort((a, b) => b.total.compareTo(a.total));
    return sortedDocs.take(limit).toList();
  }

  static List<Document> _getRecentDocuments(List<Document> documents, int limit) {
    final sortedDocs = [...documents]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sortedDocs.take(limit).toList();
  }
}

// Enhanced data models for reporting

class EnhancedDashboardStats {
  final double totalRevenue;
  final int totalQuotes;
  final int totalInvoices;
  final int totalCustomers;
  final double pendingAmount;
  final double overduAmount;
  final double paidAmount;
  final double conversionRate;
  final double averageQuoteValue;
  final double averageInvoiceValue;
  final double paymentRate;
  final List<ChartData> revenueChart;
  final List<DocumentTypeData> documentTypeChart;
  final List<StatusData> paymentStatusChart;
  final List<CustomerData> customerChart;
  final double monthlyGrowth;
  final List<QuarterlyTrend> quarterlyTrends;
  final List<TopCustomer> topCustomers;
  final CustomerActivityMetrics customerActivity;
  final Map<String, int> documentStatusBreakdown;
  final List<Document> overdueInvoices;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime lastUpdated;

  EnhancedDashboardStats({
    required this.totalRevenue,
    required this.totalQuotes,
    required this.totalInvoices,
    required this.totalCustomers,
    required this.pendingAmount,
    required this.overduAmount,
    required this.paidAmount,
    required this.conversionRate,
    required this.averageQuoteValue,
    required this.averageInvoiceValue,
    required this.paymentRate,
    required this.revenueChart,
    required this.documentTypeChart,
    required this.paymentStatusChart,
    required this.customerChart,
    required this.monthlyGrowth,
    required this.quarterlyTrends,
    required this.topCustomers,
    required this.customerActivity,
    required this.documentStatusBreakdown,
    required this.overdueInvoices,
    required this.periodStart,
    required this.periodEnd,
    required this.lastUpdated,
  });
}

// Additional data classes...

class ChartData {
  final DateTime date;
  final double amount;
  final String period;

  ChartData({required this.date, required this.amount, required this.period});
}

class CustomerData {
  final String name;
  final double revenue;
  final double percentage;

  CustomerData({required this.name, required this.revenue, required this.percentage});
}

class QuarterlyTrend {
  final String quarter;
  final double revenue;
  final int documents;
  final double averageValue;

  QuarterlyTrend({
    required this.quarter,
    required this.revenue,
    required this.documents,
    required this.averageValue,
  });
}

class TopCustomer {
  final String id;
  final String name;
  final double revenue;
  final int documentCount;
  final DateTime lastTransaction;

  TopCustomer({
    required this.id,
    required this.name,
    required this.revenue,
    required this.documentCount,
    required this.lastTransaction,
  });
}

class CustomerActivityMetrics {
  final int totalCustomers;
  final int activeCustomers;
  final int newCustomers;
  final double customerRetentionRate;

  CustomerActivityMetrics({
    required this.totalCustomers,
    required this.activeCustomers,
    required this.newCustomers,
    required this.customerRetentionRate,
  });
}

class BusinessReport {
  final String reportType;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime generatedAt;
  final String? customerId;
  final double totalRevenue;
  final int totalQuotes;
  final int totalInvoices;
  final double totalPaid;
  final double totalPending;
  final double totalOverdue;
  final double conversionRate;
  final double averageQuoteValue;
  final double averageInvoiceValue;
  final double collectionEfficiency;
  final Map<String, double> revenueByMonth;
  final Map<String, int> documentsByStatus;
  final Map<String, double> paymentsByMethod;
  final List<TopItem> topItems;
  final CustomerMetrics? customerMetrics;
  final List<Document> highValueDocuments;
  final List<Document> overdueDocuments;
  final List<Document> recentDocuments;

  BusinessReport({
    required this.reportType,
    required this.periodStart,
    required this.periodEnd,
    required this.generatedAt,
    this.customerId,
    required this.totalRevenue,
    required this.totalQuotes,
    required this.totalInvoices,
    required this.totalPaid,
    required this.totalPending,
    required this.totalOverdue,
    required this.conversionRate,
    required this.averageQuoteValue,
    required this.averageInvoiceValue,
    required this.collectionEfficiency,
    required this.revenueByMonth,
    required this.documentsByStatus,
    required this.paymentsByMethod,
    required this.topItems,
    this.customerMetrics,
    required this.highValueDocuments,
    required this.overdueDocuments,
    required this.recentDocuments,
  });
}

class SalesReport {
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime generatedAt;
  final int totalQuotes;
  final double quotesValue;
  final int acceptedQuotes;
  final int rejectedQuotes;
  final int pendingQuotes;
  final int totalInvoices;
  final double invoicesValue;
  final int paidInvoices;
  final int overdueInvoices;
  final double conversionRate;
  final double averageDealSize;
  final double salesVelocity;
  final Map<String, double> dailySales;
  final Map<String, double> weeklySales;
  final List<TopItem> topItems;
  final Map<String, double> categoryBreakdown;
  final List<TopCustomer> topCustomersByRevenue;
  final List<Customer> newCustomers;

  SalesReport({
    required this.periodStart,
    required this.periodEnd,
    required this.generatedAt,
    required this.totalQuotes,
    required this.quotesValue,
    required this.acceptedQuotes,
    required this.rejectedQuotes,
    required this.pendingQuotes,
    required this.totalInvoices,
    required this.invoicesValue,
    required this.paidInvoices,
    required this.overdueInvoices,
    required this.conversionRate,
    required this.averageDealSize,
    required this.salesVelocity,
    required this.dailySales,
    required this.weeklySales,
    required this.topItems,
    required this.categoryBreakdown,
    required this.topCustomersByRevenue,
    required this.newCustomers,
  });
}

// Additional helper classes...

class TopItem {
  final String name;
  final double revenue;
  final int quantity;
  final double averagePrice;

  TopItem({
    required this.name,
    required this.revenue,
    required this.quantity,
    required this.averagePrice,
  });
}

class CustomerMetrics {
  final int totalCustomers;
  final int activeCustomers;
  final double averageCustomerValue;
  final double customerRetentionRate;

  CustomerMetrics({
    required this.totalCustomers,
    required this.activeCustomers,
    required this.averageCustomerValue,
    required this.customerRetentionRate,
  });
}