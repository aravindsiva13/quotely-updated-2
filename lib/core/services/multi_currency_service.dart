// lib/core/services/multi_currency_service.dart - COMPLETE MULTI-CURRENCY SUPPORT SERVICE
import 'dart:convert';
import 'dart:math' as math;
import '../../data/models/customer.dart';
import '../../data/models/document.dart';
import '../constants/app_constants.dart';
import 'storage_service.dart';

class MultiCurrencyService {
  static const String _exchangeRatesKey = 'exchange_rates';
  static const String _currencySettingsKey = 'currency_settings';
  static const String _currencyHistoryKey = 'currency_history';
  
  /// Get all supported currencies
  static Map<String, String> get supportedCurrencies => AppConstants.supportedCurrencies;
  
  /// Get currency symbol for currency code
  static String getCurrencySymbol(String currencyCode) {
    return supportedCurrencies[currencyCode.toUpperCase()] ?? currencyCode;
  }
  
  /// Get currency display name
  static String getCurrencyDisplayName(String currencyCode) {
    final currencyNames = {
      'USD': 'US Dollar',
      'EUR': 'Euro',
      'GBP': 'British Pound',
      'JPY': 'Japanese Yen',
      'CAD': 'Canadian Dollar',
      'AUD': 'Australian Dollar',
      'CHF': 'Swiss Franc',
      'CNY': 'Chinese Yuan',
      'INR': 'Indian Rupee',
      'BRL': 'Brazilian Real',
      'RUB': 'Russian Ruble',
      'KRW': 'South Korean Won',
      'SEK': 'Swedish Krona',
      'NOK': 'Norwegian Krone',
      'DKK': 'Danish Krone',
      'PLN': 'Polish Zloty',
      'CZK': 'Czech Koruna',
      'HUF': 'Hungarian Forint',
      'TRY': 'Turkish Lira',
      'ZAR': 'South African Rand',
      'MXN': 'Mexican Peso',
      'SGD': 'Singapore Dollar',
      'HKD': 'Hong Kong Dollar',
      'THB': 'Thai Baht',
      'MYR': 'Malaysian Ringgit',
      'PHP': 'Philippine Peso',
      'IDR': 'Indonesian Rupiah',
      'VND': 'Vietnamese Dong',
      'ILS': 'Israeli Shekel',
      'AED': 'UAE Dirham',
      'SAR': 'Saudi Riyal',
      'QAR': 'Qatari Riyal',
      'KWD': 'Kuwaiti Dinar',
      'BHD': 'Bahraini Dinar',
      'OMR': 'Omani Rial',
      'JOD': 'Jordanian Dinar',
      'LBP': 'Lebanese Pound',
      'EGP': 'Egyptian Pound',
    };
    
    return currencyNames[currencyCode.toUpperCase()] ?? currencyCode;
  }
  
  /// Get currency flag emoji
  static String getCurrencyFlag(String currencyCode) {
    final flags = {
      'USD': '🇺🇸', 'EUR': '🇪🇺', 'GBP': '🇬🇧', 'JPY': '🇯🇵', 'CAD': '🇨🇦',
      'AUD': '🇦🇺', 'CHF': '🇨🇭', 'CNY': '🇨🇳', 'INR': '🇮🇳', 'BRL': '🇧🇷',
      'RUB': '🇷🇺', 'KRW': '🇰🇷', 'SEK': '🇸🇪', 'NOK': '🇳🇴', 'DKK': '🇩🇰',
      'PLN': '🇵🇱', 'CZK': '🇨🇿', 'HUF': '🇭🇺', 'TRY': '🇹🇷', 'ZAR': '🇿🇦',
      'MXN': '🇲🇽', 'SGD': '🇸🇬', 'HKD': '🇭🇰', 'THB': '🇹🇭', 'MYR': '🇲🇾',
      'PHP': '🇵🇭', 'IDR': '🇮🇩', 'VND': '🇻🇳', 'ILS': '🇮🇱', 'AED': '🇦🇪',
      'SAR': '🇸🇦', 'QAR': '🇶🇦', 'KWD': '🇰🇼', 'BHD': '🇧🇭', 'OMR': '🇴🇲',
      'JOD': '🇯🇴', 'LBP': '🇱🇧', 'EGP': '🇪🇬',
    };
    
    return flags[currencyCode.toUpperCase()] ?? '💱';
  }
  
  /// Format amount with currency
  static String formatCurrency(double amount, String currencyCode, {bool showCode = false}) {
    final symbol = getCurrencySymbol(currencyCode);
    final formattedAmount = formatAmount(amount, currencyCode);
    
    if (showCode) {
      return '$symbol$formattedAmount $currencyCode';
    }
    return '$symbol$formattedAmount';
  }
  
  /// Format amount based on currency rules
  static String formatAmount(double amount, String currencyCode) {
    switch (currencyCode.toUpperCase()) {
      case 'JPY':
      case 'KRW':
      case 'VND':
      case 'IDR':
        // No decimal places for these currencies
        return _formatNumber(amount, 0);
      case 'BHD':
      case 'JOD':
      case 'KWD':
      case 'OMR':
        // 3 decimal places for these currencies
        return _formatNumber(amount, 3);
      default:
        // 2 decimal places for most currencies
        return _formatNumber(amount, 2);
    }
  }
  
  /// Format number with thousand separators
  static String _formatNumber(double amount, int decimals) {
    final formatted = amount.toStringAsFixed(decimals);
    final parts = formatted.split('.');
    final whole = parts[0];
    final decimal = parts.length > 1 ? parts[1] : '';
    
    // Add thousand separators
    final regex = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final wholeWithCommas = whole.replaceAllMapped(regex, (match) => '${match.group(1)},');
    
    return decimals > 0 && decimal.isNotEmpty 
        ? '$wholeWithCommas.$decimal'
        : wholeWithCommas;
  }
  
  /// Format amount in compact form (e.g., 1.2K, 2.5M)
  static String formatCompactAmount(double amount, String currencyCode) {
    final symbol = getCurrencySymbol(currencyCode);
    
    if (amount < 1000) {
      return '$symbol${formatAmount(amount, currencyCode)}';
    } else if (amount < 1000000) {
      return '$symbol${(amount / 1000).toStringAsFixed(1)}K';
    } else if (amount < 1000000000) {
      return '$symbol${(amount / 1000000).toStringAsFixed(1)}M';
    } else {
      return '$symbol${(amount / 1000000000).toStringAsFixed(1)}B';
    }
  }
  
  /// Convert amount from one currency to another
  static Future<double> convertCurrency({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) async {
    if (fromCurrency.toUpperCase() == toCurrency.toUpperCase()) {
      return amount;
    }
    
    final exchangeRates = await getExchangeRates();
    final fromRate = exchangeRates[fromCurrency.toUpperCase()] ?? 1.0;
    final toRate = exchangeRates[toCurrency.toUpperCase()] ?? 1.0;
    
    // Convert to USD first, then to target currency
    final usdAmount = amount / fromRate;
    return usdAmount * toRate;
  }
  
  /// Get exchange rates (USD as base currency)
  static Future<Map<String, double>> getExchangeRates() async {
    try {
      final data = await StorageService.getData(_exchangeRatesKey);
      if (data != null) {
        final rates = Map<String, dynamic>.from(jsonDecode(data));
        return rates.map((key, value) => MapEntry(key, (value as num).toDouble()));
      }
      
      // Return default rates if no data found
      return _getDefaultExchangeRates();
    } catch (e) {
      return _getDefaultExchangeRates();
    }
  }
  
  /// Update exchange rates
  static Future<bool> updateExchangeRates(Map<String, double> rates) async {
    try {
      // Store previous rates for history
      final currentRates = await getExchangeRates();
      await _storeRateHistory(currentRates);
      
      final ratesWithTimestamp = {
        ...rates,
        '_last_updated': DateTime.now().millisecondsSinceEpoch,
        '_source': 'manual_update',
      };
      
      await StorageService.saveData(_exchangeRatesKey, jsonEncode(ratesWithTimestamp));
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Get default exchange rates (approximate values for demo)
  static Map<String, double> _getDefaultExchangeRates() {
    return {
      'USD': 1.0,      // Base currency
      'EUR': 0.85,     // Euro
      'GBP': 0.73,     // British Pound
      'JPY': 110.0,    // Japanese Yen
      'CAD': 1.25,     // Canadian Dollar
      'AUD': 1.35,     // Australian Dollar
      'CHF': 0.92,     // Swiss Franc
      'CNY': 6.45,     // Chinese Yuan
      'INR': 74.5,     // Indian Rupee
      'BRL': 5.2,      // Brazilian Real
      'RUB': 75.0,     // Russian Ruble
      'KRW': 1180.0,   // South Korean Won
      'SEK': 8.6,      // Swedish Krona
      'NOK': 8.5,      // Norwegian Krone
      'DKK': 6.4,      // Danish Krone
      'PLN': 3.9,      // Polish Zloty
      'CZK': 22.0,     // Czech Koruna
      'HUF': 300.0,    // Hungarian Forint
      'TRY': 8.5,      // Turkish Lira
      'ZAR': 14.2,     // South African Rand
      'MXN': 20.0,     // Mexican Peso
      'SGD': 1.35,     // Singapore Dollar
      'HKD': 7.8,      // Hong Kong Dollar
      'THB': 32.0,     // Thai Baht
      'MYR': 4.2,      // Malaysian Ringgit
      'PHP': 50.0,     // Philippine Peso
      'IDR': 14200.0,  // Indonesian Rupiah
      'VND': 23000.0,  // Vietnamese Dong
      'ILS': 3.2,      // Israeli Shekel
      'AED': 3.67,     // UAE Dirham
      'SAR': 3.75,     // Saudi Riyal
      'QAR': 3.64,     // Qatari Riyal
      'KWD': 0.30,     // Kuwaiti Dinar
      'BHD': 0.38,     // Bahraini Dinar
      'OMR': 0.38,     // Omani Rial
      'JOD': 0.71,     // Jordanian Dinar
      'LBP': 1500.0,   // Lebanese Pound
      'EGP': 15.7,     // Egyptian Pound
    };
  }
  
  /// Store exchange rate history
  static Future<void> _storeRateHistory(Map<String, double> rates) async {
    try {
      final historyData = await StorageService.getData(_currencyHistoryKey);
      List<Map<String, dynamic>> history = [];
      
      if (historyData != null) {
        history = List<Map<String, dynamic>>.from(jsonDecode(historyData));
      }
      
      // Add current rates to history
      history.add({
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'rates': rates,
      });
      
      // Keep only last 30 entries
      if (history.length > 30) {
        history = history.sublist(history.length - 30);
      }
      
      await StorageService.saveData(_currencyHistoryKey, jsonEncode(history));
    } catch (e) {
      // Silently fail - history is not critical
    }
  }
  
  /// Get exchange rate history
  static Future<List<ExchangeRateHistory>> getExchangeRateHistory() async {
    try {
      final historyData = await StorageService.getData(_currencyHistoryKey);
      if (historyData == null) return [];
      
      final history = List<Map<String, dynamic>>.from(jsonDecode(historyData));
      return history.map((entry) => ExchangeRateHistory(
        timestamp: DateTime.fromMillisecondsSinceEpoch(entry['timestamp']),
        rates: Map<String, double>.from(entry['rates']),
      )).toList();
    } catch (e) {
      return [];
    }
  }
  
  /// Get currency settings
  static Future<CurrencySettings> getCurrencySettings() async {
    try {
      final data = await StorageService.getData(_currencySettingsKey);
      if (data != null) {
        return CurrencySettings.fromJson(jsonDecode(data));
      }
      return CurrencySettings.defaultSettings();
    } catch (e) {
      return CurrencySettings.defaultSettings();
    }
  }
  
  /// Save currency settings
  static Future<bool> saveCurrencySettings(CurrencySettings settings) async {
    try {
      await StorageService.saveData(_currencySettingsKey, jsonEncode(settings.toJson()));
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Get customer's preferred currency
  static String getCustomerPreferredCurrency(Customer customer) {
    return customer.preferredCurrency.isNotEmpty 
        ? customer.preferredCurrency 
        : AppConstants.defaultCurrency;
  }
  
  /// Get currency for new document based on customer preference
  static Future<CurrencyInfo> getDocumentCurrency(Customer customer) async {
    final settings = await getCurrencySettings();
    
    String currency;
    if (settings.useCustomerPreferredCurrency && customer.preferredCurrency.isNotEmpty) {
      currency = customer.preferredCurrency;
    } else {
      currency = settings.defaultCurrency;
    }
    
    return CurrencyInfo(
      code: currency,
      symbol: getCurrencySymbol(currency),
      name: getCurrencyDisplayName(currency),
      flag: getCurrencyFlag(currency),
    );
  }
  
  /// Convert document to different currency
  static Future<DocumentConversionResult> convertDocument({
    required Document document,
    required String targetCurrency,
  }) async {
    try {
      if (document.currency.toUpperCase() == targetCurrency.toUpperCase()) {
        return DocumentConversionResult(
          success: true,
          convertedDocument: document,
          conversionRate: 1.0,
        );
      }
      
      final conversionRate = await getConversionRate(
        from: document.currency,
        to: targetCurrency,
      );
      
      // Convert all amounts
      final convertedItems = document.items.map((item) => item.copyWith(
        unitPrice: item.unitPrice * conversionRate,
        total: item.total * conversionRate,
      )).toList();
      
      final convertedDocument = document.copyWith(
        currency: targetCurrency.toUpperCase(),
        currencySymbol: getCurrencySymbol(targetCurrency),
        items: convertedItems,
        subtotal: document.subtotal * conversionRate,
        taxAmount: document.taxAmount * conversionRate,
        discountAmount: document.discountAmount * conversionRate,
        total: document.total * conversionRate,
        paidAmount: document.paidAmount * conversionRate,
        remainingAmount: document.remainingAmount * conversionRate,
        updatedAt: DateTime.now(),
      );
      
      // Update payment records if any
      final convertedPayments = document.payments.map((payment) => 
        PaymentRecord(
          id: payment.id,
          documentId: payment.documentId,
          amount: payment.amount * conversionRate,
          date: payment.date,
          method: payment.method,
          reference: payment.reference,
          notes: payment.notes,
          createdAt: payment.createdAt,
        )
      ).toList();
      
      return DocumentConversionResult(
        success: true,
        convertedDocument: convertedDocument.copyWith(payments: convertedPayments),
        conversionRate: conversionRate,
        originalCurrency: document.currency,
        targetCurrency: targetCurrency.toUpperCase(),
      );
    } catch (e) {
      return DocumentConversionResult(
        success: false,
        error: 'Failed to convert document currency: $e',
      );
    }
  }
  
  /// Get conversion rate between two currencies
  static Future<double> getConversionRate({
    required String from,
    required String to,
  }) async {
    if (from.toUpperCase() == to.toUpperCase()) return 1.0;
    
    final rates = await getExchangeRates();
    final fromRate = rates[from.toUpperCase()] ?? 1.0;
    final toRate = rates[to.toUpperCase()] ?? 1.0;
    
    return toRate / fromRate;
  }
  
  /// Get conversion rate with historical data
  static Future<CurrencyConversion> getDetailedConversionRate({
    required String from,
    required String to,
    double amount = 1.0,
  }) async {
    final currentRate = await getConversionRate(from: from, to: to);
    final convertedAmount = amount * currentRate;
    
    // Get historical rate (previous day) for trend calculation
    final history = await getExchangeRateHistory();
    double? previousRate;
    double trend = 0.0;
    
    if (history.isNotEmpty) {
      final previousRates = history.last.rates;
      final fromPrevious = previousRates[from.toUpperCase()] ?? 1.0;
      final toPrevious = previousRates[to.toUpperCase()] ?? 1.0;
      previousRate = toPrevious / fromPrevious;
      
      if (previousRate != null && previousRate > 0) {
        trend = ((currentRate - previousRate) / previousRate) * 100;
      }
    }
    
    return CurrencyConversion(
      fromCurrency: from.toUpperCase(),
      toCurrency: to.toUpperCase(),
      rate: currentRate,
      amount: amount,
      convertedAmount: convertedAmount,
      trend: trend,
      lastUpdated: DateTime.now(),
    );
  }
  
  /// Get multi-currency summary for documents
  static Future<MultiCurrencySummary> getMultiCurrencySummary(List<Document> documents) async {
    final currencyTotals = <String, CurrencyTotal>{};
    final settings = await getCurrencySettings();
    
    // Group documents by currency
    for (final doc in documents) {
      final currency = doc.currency.toUpperCase();
      if (!currencyTotals.containsKey(currency)) {
        currencyTotals[currency] = CurrencyTotal(
          currency: currency,
          symbol: getCurrencySymbol(currency),
          flag: getCurrencyFlag(currency),
          totalAmount: 0,
          paidAmount: 0,
          pendingAmount: 0,
          documentCount: 0,
        );
      }
      
      final total = currencyTotals[currency]!;
      currencyTotals[currency] = CurrencyTotal(
        currency: currency,
        symbol: total.symbol,
        flag: total.flag,
        totalAmount: total.totalAmount + doc.total,
        paidAmount: total.paidAmount + doc.paidAmount,
        pendingAmount: total.pendingAmount + doc.remainingAmount,
        documentCount: total.documentCount + 1,
      );
    }
    
    // Convert all to base currency for overall total
    double overallTotal = 0;
    double overallPaid = 0;
    double overallPending = 0;
    
    for (final total in currencyTotals.values) {
      final convertedTotal = await convertCurrency(
        amount: total.totalAmount,
        fromCurrency: total.currency,
        toCurrency: settings.baseCurrency,
      );
      final convertedPaid = await convertCurrency(
        amount: total.paidAmount,
        fromCurrency: total.currency,
        toCurrency: settings.baseCurrency,
      );
      final convertedPending = await convertCurrency(
        amount: total.pendingAmount,
        fromCurrency: total.currency,
        toCurrency: settings.baseCurrency,
      );
      
      overallTotal += convertedTotal;
      overallPaid += convertedPaid;
      overallPending += convertedPending;
    }
    
    return MultiCurrencySummary(
      currencyTotals: currencyTotals.values.toList()
        ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount)),
      baseCurrency: settings.baseCurrency,
      baseCurrencySymbol: getCurrencySymbol(settings.baseCurrency),
      overallTotal: overallTotal,
      overallPaid: overallPaid,
      overallPending: overallPending,
      lastUpdated: DateTime.now(),
    );
  }
  
  /// Get popular currencies based on usage
  static Future<List<CurrencyUsage>> getPopularCurrencies() async {
    try {
      final documents = await StorageService.getAllDocuments();
      final customers = await StorageService.getAllCustomers();
      final currencyCount = <String, CurrencyUsage>{};
      
      // Count document currencies
      for (final doc in documents) {
        final currency = doc.currency.toUpperCase();
        if (!currencyCount.containsKey(currency)) {
          currencyCount[currency] = CurrencyUsage(
            currency: currency,
            symbol: getCurrencySymbol(currency),
            name: getCurrencyDisplayName(currency),
            flag: getCurrencyFlag(currency),
            documentCount: 0,
            customerCount: 0,
            totalValue: 0,
          );
        }
        
        final usage = currencyCount[currency]!;
        currencyCount[currency] = CurrencyUsage(
          currency: currency,
          symbol: usage.symbol,
          name: usage.name,
          flag: usage.flag,
          documentCount: usage.documentCount + 1,
          customerCount: usage.customerCount,
          totalValue: usage.totalValue + doc.total,
        );
      }
      
      // Count customer preferred currencies
      for (final customer in customers) {
        if (customer.preferredCurrency.isNotEmpty) {
          final currency = customer.preferredCurrency.toUpperCase();
          if (currencyCount.containsKey(currency)) {
            final usage = currencyCount[currency]!;
            currencyCount[currency] = CurrencyUsage(
              currency: currency,
              symbol: usage.symbol,
              name: usage.name,
              flag: usage.flag,
              documentCount: usage.documentCount,
              customerCount: usage.customerCount + 1,
              totalValue: usage.totalValue,
            );
          }
        }
      }
      
      final sortedUsage = currencyCount.values.toList()
        ..sort((a, b) => (b.documentCount + b.customerCount).compareTo(a.documentCount + a.customerCount));
      
      return sortedUsage.take(10).toList();
    } catch (e) {
      // Return default popular currencies
      return [
        CurrencyUsage(currency: 'USD', symbol: '\$', name: 'US Dollar', flag: '🇺🇸', documentCount: 0, customerCount: 0, totalValue: 0),
        CurrencyUsage(currency: 'EUR', symbol: '€', name: 'Euro', flag: '🇪🇺', documentCount: 0, customerCount: 0, totalValue: 0),
        CurrencyUsage(currency: 'GBP', symbol: '£', name: 'British Pound', flag: '🇬🇧', documentCount: 0, customerCount: 0, totalValue: 0),
        CurrencyUsage(currency: 'JPY', symbol: '¥', name: 'Japanese Yen', flag: '🇯🇵', documentCount: 0, customerCount: 0, totalValue: 0),
        CurrencyUsage(currency: 'CAD', symbol: 'C\$', name: 'Canadian Dollar', flag: '🇨🇦', documentCount: 0, customerCount: 0, totalValue: 0),
        CurrencyUsage(currency: 'AUD', symbol: 'A\$', name: 'Australian Dollar', flag: '🇦🇺', documentCount: 0, customerCount: 0, totalValue: 0),
      ];
    }
  }
  
  /// Validate currency code
  static bool isValidCurrency(String currencyCode) {
    return supportedCurrencies.containsKey(currencyCode.toUpperCase());
  }
  
  /// Get currency by region/country
  static List<CurrencyInfo> getCurrenciesByRegion(String region) {
    final regionCurrencies = {
      'North America': ['USD', 'CAD', 'MXN'],
      'Europe': ['EUR', 'GBP', 'CHF', 'SEK', 'NOK', 'DKK', 'PLN', 'CZK', 'HUF'],
      'Asia': ['JPY', 'CNY', 'INR', 'KRW', 'SGD', 'HKD', 'THB', 'MYR', 'PHP', 'IDR', 'VND'],
      'Middle East': ['AED', 'SAR', 'QAR', 'KWD', 'BHD', 'OMR', 'JOD', 'ILS'],
      'Africa': ['ZAR', 'EGP'],
      'South America': ['BRL'],
      'Oceania': ['AUD'],
    };
    
    final currencies = regionCurrencies[region] ?? [];
    return currencies.map((code) => CurrencyInfo(
      code: code,
      symbol: getCurrencySymbol(code),
      name: getCurrencyDisplayName(code),
      flag: getCurrencyFlag(code),
    )).toList();
  }
  
  /// Get currency statistics
  static Future<CurrencyStatistics> getCurrencyStatistics() async {
    try {
      final documents = await StorageService.getAllDocuments();
      final customers = await StorageService.getAllCustomers();
      
      final documentCurrencies = <String, int>{};
      final customerCurrencies = <String, int>{};
      double totalValueUSD = 0;
      
      // Analyze document currencies
      for (final doc in documents) {
        documentCurrencies[doc.currency] = (documentCurrencies[doc.currency] ?? 0) + 1;
        
        // Convert to USD for total value
        final usdValue = await convertCurrency(
          amount: doc.total,
          fromCurrency: doc.currency,
          toCurrency: 'USD',
        );
        totalValueUSD += usdValue;
      }
      
      // Analyze customer preferred currencies
      for (final customer in customers) {
        if (customer.preferredCurrency.isNotEmpty) {
          customerCurrencies[customer.preferredCurrency] = 
              (customerCurrencies[customer.preferredCurrency] ?? 0) + 1;
        }
      }
      
      return CurrencyStatistics(
        totalDocuments: documents.length,
        totalCustomers: customers.length,
        documentCurrencies: documentCurrencies,
        customerCurrencies: customerCurrencies,
        totalValueUSD: totalValueUSD,
        mostUsedCurrency: documentCurrencies.isNotEmpty 
            ? documentCurrencies.entries.reduce((a, b) => a.value > b.value ? a : b).key
            : 'USD',
        exchangeRatesLastUpdated: await _getExchangeRatesLastUpdated(),
        supportedCurrenciesCount: supportedCurrencies.length,
        activeCurrenciesCount: documentCurrencies.length,
      );
    } catch (e) {
      return CurrencyStatistics.empty();
    }
  }
  
  /// Get when exchange rates were last updated
  static Future<DateTime?> _getExchangeRatesLastUpdated() async {
    try {
      final data = await StorageService.getData(_exchangeRatesKey);
      if (data != null) {
        final rates = Map<String, dynamic>.from(jsonDecode(data));
        final timestamp = rates['_last_updated'] as int?;
        if (timestamp != null) {
          return DateTime.fromMillisecondsSinceEpoch(timestamp);
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  /// Simulate fetching live exchange rates (in a real app, this would call an API)
  static Future<Map<String, double>> fetchLiveExchangeRates() async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 2));
    
    // Simulate rate fluctuations
    final baseRates = _getDefaultExchangeRates();
    final fluctuatedRates = <String, double>{};
    
    for (final entry in baseRates.entries) {
      // Add random fluctuation of ±2%
      final fluctuation = (math.Random().nextDouble() - 0.5) * 0.04;
      fluctuatedRates[entry.key] = entry.value * (1 + fluctuation);
    }
    
    return fluctuatedRates;
  }
  
  /// Update exchange rates from live source
  static Future<ExchangeRateUpdateResult> updateExchangeRatesFromLiveSource() async {
    try {
      final liveRates = await fetchLiveExchangeRates();
      final success = await updateExchangeRates(liveRates);
      
      return ExchangeRateUpdateResult(
        success: success,
        updatedAt: DateTime.now(),
        ratesCount: liveRates.length,
        source: 'live_api',
      );
    } catch (e) {
      return ExchangeRateUpdateResult(
        success: false,
        error: e.toString(),
      );
    }
  }
  
  /// Get currency trend analysis
  static Future<CurrencyTrendAnalysis> getCurrencyTrendAnalysis(String currencyCode) async {
    try {
      final history = await getExchangeRateHistory();
      if (history.isEmpty) {
        return CurrencyTrendAnalysis(
          currency: currencyCode,
          trend: CurrencyTrend.stable,
          changePercent: 0.0,
          dataPoints: [],
        );
      }
      
      final rates = history.map((h) => h.rates[currencyCode.toUpperCase()] ?? 1.0).toList();
      
      if (rates.length < 2) {
        return CurrencyTrendAnalysis(
          currency: currencyCode,
          trend: CurrencyTrend.stable,
          changePercent: 0.0,
          dataPoints: rates.map((r) => CurrencyDataPoint(
            value: r,
            timestamp: DateTime.now(),
          )).toList(),
        );
      }
      
      final firstRate = rates.first;
      final lastRate = rates.last;
      final changePercent = ((lastRate - firstRate) / firstRate) * 100;
      
      CurrencyTrend trend;
      if (changePercent > 1.0) {
        trend = CurrencyTrend.rising;
      } else if (changePercent < -1.0) {
        trend = CurrencyTrend.falling;
      } else {
        trend = CurrencyTrend.stable;
      }
      
      final dataPoints = history.asMap().entries.map((entry) {
        return CurrencyDataPoint(
          value: entry.value.rates[currencyCode.toUpperCase()] ?? 1.0,
          timestamp: entry.value.timestamp,
        );
      }).toList();
      
      return CurrencyTrendAnalysis(
        currency: currencyCode,
        trend: trend,
        changePercent: changePercent,
        dataPoints: dataPoints,
        volatility: _calculateVolatility(rates),
        averageRate: rates.reduce((a, b) => a + b) / rates.length,
      );
    } catch (e) {
      return CurrencyTrendAnalysis(
        currency: currencyCode,
        trend: CurrencyTrend.stable,
        changePercent: 0.0,
        dataPoints: [],
      );
    }
  }
  
  /// Calculate currency volatility
  static double _calculateVolatility(List<double> rates) {
    if (rates.length < 2) return 0.0;
    
    final mean = rates.reduce((a, b) => a + b) / rates.length;
    final variance = rates
        .map((rate) => math.pow(rate - mean, 2))
        .reduce((a, b) => a + b) / rates.length;
    
    return math.sqrt(variance);
  }
  
  /// Get currency comparison
  static Future<CurrencyComparison> compareCurrencies(
    String baseCurrency, 
    List<String> compareCurrencies
  ) async {
    final comparisons = <String, CurrencyConversion>{};
    
    for (final currency in compareCurrencies) {
      final conversion = await getDetailedConversionRate(
        from: baseCurrency,
        to: currency,
      );
      comparisons[currency] = conversion;
    }
    
    return CurrencyComparison(
      baseCurrency: baseCurrency,
      comparisons: comparisons,
      lastUpdated: DateTime.now(),
    );
  }
  
  /// Reset to default currencies
  static Future<void> resetToDefaultCurrencies() async {
    final defaultSettings = CurrencySettings.defaultSettings();
    await saveCurrencySettings(defaultSettings);
    
    final defaultRates = _getDefaultExchangeRates();
    await updateExchangeRates(defaultRates);
  }
  
  /// Export currency data
  static Future<Map<String, dynamic>> exportCurrencyData() async {
    final settings = await getCurrencySettings();
    final rates = await getExchangeRates();
    final history = await getExchangeRateHistory();
    final statistics = await getCurrencyStatistics();
    
    return {
      'settings': settings.toJson(),
      'exchange_rates': rates,
      'rate_history': history.map((h) => {
        'timestamp': h.timestamp.millisecondsSinceEpoch,
        'rates': h.rates,
      }).toList(),
      'statistics': {
        'total_documents': statistics.totalDocuments,
        'total_customers': statistics.totalCustomers,
        'document_currencies': statistics.documentCurrencies,
        'customer_currencies': statistics.customerCurrencies,
        'total_value_usd': statistics.totalValueUSD,
        'most_used_currency': statistics.mostUsedCurrency,
        'supported_currencies_count': statistics.supportedCurrenciesCount,
        'active_currencies_count': statistics.activeCurrenciesCount,
      },
      'exported_at': DateTime.now().toIso8601String(),
      'version': '1.0',
    };
  }
  
  /// Import currency data
  static Future<bool> importCurrencyData(Map<String, dynamic> data) async {
    try {
      // Validate data structure
      if (!data.containsKey('settings') || !data.containsKey('exchange_rates')) {
        return false;
      }
      
      // Import settings
      final settings = CurrencySettings.fromJson(data['settings']);
      await saveCurrencySettings(settings);
      
      // Import exchange rates
      final rates = Map<String, double>.from(data['exchange_rates']);
      await updateExchangeRates(rates);
      
      // Import history if available
      if (data.containsKey('rate_history')) {
        final historyData = List<Map<String, dynamic>>.from(data['rate_history']);
        await StorageService.saveData(_currencyHistoryKey, jsonEncode(historyData));
      }
      
      return true;
    } catch (e) {
      return false;
    }
  }
}

/// Currency settings model
class CurrencySettings {
  final String defaultCurrency;
  final String baseCurrency;
  final bool useCustomerPreferredCurrency;
  final bool showCurrencyInDocumentList;
  final bool autoUpdateExchangeRates;
  final int exchangeRateUpdateFrequency; // hours
  final bool allowCurrencyConversion;
  final List<String> favoriteCurrencies;
  final bool showCurrencyTrends;
  final bool enableMultiCurrencyReports;
  final String rateDisplayFormat; // 'decimal' or 'percentage'

  CurrencySettings({
    this.defaultCurrency = 'USD',
    this.baseCurrency = 'USD',
    this.useCustomerPreferredCurrency = true,
    this.showCurrencyInDocumentList = true,
    this.autoUpdateExchangeRates = false,
    this.exchangeRateUpdateFrequency = 24,
    this.allowCurrencyConversion = true,
    this.favoriteCurrencies = const ['USD', 'EUR', 'GBP'],
    this.showCurrencyTrends = true,
    this.enableMultiCurrencyReports = true,
    this.rateDisplayFormat = 'decimal',
  });

  factory CurrencySettings.fromJson(Map<String, dynamic> json) {
    return CurrencySettings(
      defaultCurrency: json['default_currency'] ?? 'USD',
      baseCurrency: json['base_currency'] ?? 'USD',
      useCustomerPreferredCurrency: json['use_customer_preferred_currency'] ?? true,
      showCurrencyInDocumentList: json['show_currency_in_document_list'] ?? true,
      autoUpdateExchangeRates: json['auto_update_exchange_rates'] ?? false,
      exchangeRateUpdateFrequency: json['exchange_rate_update_frequency'] ?? 24,
      allowCurrencyConversion: json['allow_currency_conversion'] ?? true,
      favoriteCurrencies: json['favorite_currencies'] != null 
          ? List<String>.from(json['favorite_currencies'])
          : ['USD', 'EUR', 'GBP'],
      showCurrencyTrends: json['show_currency_trends'] ?? true,
      enableMultiCurrencyReports: json['enable_multi_currency_reports'] ?? true,
      rateDisplayFormat: json['rate_display_format'] ?? 'decimal',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'default_currency': defaultCurrency,
      'base_currency': baseCurrency,
      'use_customer_preferred_currency': useCustomerPreferredCurrency,
      'show_currency_in_document_list': showCurrencyInDocumentList,
      'auto_update_exchange_rates': autoUpdateExchangeRates,
      'exchange_rate_update_frequency': exchangeRateUpdateFrequency,
      'allow_currency_conversion': allowCurrencyConversion,
      'favorite_currencies': favoriteCurrencies,
      'show_currency_trends': showCurrencyTrends,
      'enable_multi_currency_reports': enableMultiCurrencyReports,
      'rate_display_format': rateDisplayFormat,
    };
  }

  factory CurrencySettings.defaultSettings() {
    return CurrencySettings();
  }

  CurrencySettings copyWith({
    String? defaultCurrency,
    String? baseCurrency,
    bool? useCustomerPreferredCurrency,
    bool? showCurrencyInDocumentList,
    bool? autoUpdateExchangeRates,
    int? exchangeRateUpdateFrequency,
    bool? allowCurrencyConversion,
    List<String>? favoriteCurrencies,
    bool? showCurrencyTrends,
    bool? enableMultiCurrencyReports,
    String? rateDisplayFormat,
  }) {
    return CurrencySettings(
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      useCustomerPreferredCurrency: useCustomerPreferredCurrency ?? this.useCustomerPreferredCurrency,
      showCurrencyInDocumentList: showCurrencyInDocumentList ?? this.showCurrencyInDocumentList,
      autoUpdateExchangeRates: autoUpdateExchangeRates ?? this.autoUpdateExchangeRates,
      exchangeRateUpdateFrequency: exchangeRateUpdateFrequency ?? this.exchangeRateUpdateFrequency,
      allowCurrencyConversion: allowCurrencyConversion ?? this.allowCurrencyConversion,
      favoriteCurrencies: favoriteCurrencies ?? this.favoriteCurrencies,
      showCurrencyTrends: showCurrencyTrends ?? this.showCurrencyTrends,
      enableMultiCurrencyReports: enableMultiCurrencyReports ?? this.enableMultiCurrencyReports,
      rateDisplayFormat: rateDisplayFormat ?? this.rateDisplayFormat,
    );
  }
}

/// Currency info model
class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;
  final String flag;

  CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.name,
    required this.flag,
  });

  @override
  String toString() => '$code ($symbol) - $name';
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CurrencyInfo && other.code == code;
  }

  @override
  int get hashCode => code.hashCode;
}

/// Currency usage model
class CurrencyUsage {
  final String currency;
  final String symbol;
  final String name;
  final String flag;
  final int documentCount;
  final int customerCount;
  final double totalValue;

  CurrencyUsage({
    required this.currency,
    required this.symbol,
    required this.name,
    required this.flag,
    required this.documentCount,
    required this.customerCount,
    required this.totalValue,
  });

  int get totalUsage => documentCount + customerCount;
  bool get isActive => totalUsage > 0;
}

/// Document conversion result
class DocumentConversionResult {
  final bool success;
  final Document? convertedDocument;
  final double? conversionRate;
  final String? originalCurrency;
  final String? targetCurrency;
  final String? error;

  DocumentConversionResult({
    required this.success,
    this.convertedDocument,
    this.conversionRate,
    this.originalCurrency,
    this.targetCurrency,
    this.error,
  });
}

/// Currency conversion model
class CurrencyConversion {
  final String fromCurrency;
  final String toCurrency;
  final double rate;
  final double amount;
  final double convertedAmount;
  final double trend;
  final DateTime lastUpdated;

  CurrencyConversion({
    required this.fromCurrency,
    required this.toCurrency,
    required this.rate,
    required this.amount,
    required this.convertedAmount,
    required this.trend,
    required this.lastUpdated,
  });

  bool get isRising => trend > 0;
  bool get isFalling => trend < 0;
  bool get isStable => trend == 0;
  String get trendText => isRising ? '+${trend.toStringAsFixed(2)}%' : '${trend.toStringAsFixed(2)}%';
}

/// Multi-currency summary
class MultiCurrencySummary {
  final List<CurrencyTotal> currencyTotals;
  final String baseCurrency;
  final String baseCurrencySymbol;
  final double overallTotal;
  final double overallPaid;
  final double overallPending;
  final DateTime lastUpdated;

  MultiCurrencySummary({
    required this.currencyTotals,
    required this.baseCurrency,
    required this.baseCurrencySymbol,
    required this.overallTotal,
    required this.overallPaid,
    required this.overallPending,
    required this.lastUpdated,
  });

  int get totalCurrencies => currencyTotals.length;
  int get totalDocuments => currencyTotals.fold(0, (sum, total) => sum + total.documentCount);
  bool get hasMultipleCurrencies => totalCurrencies > 1;
  double get collectionEfficiency => overallTotal > 0 ? (overallPaid / overallTotal) * 100 : 0;
}

/// Currency total model
class CurrencyTotal {
  final String currency;
  final String symbol;
  final String flag;
  final double totalAmount;
  final double paidAmount;
  final double pendingAmount;
  final int documentCount;

  CurrencyTotal({
    required this.currency,
    required this.symbol,
    required this.flag,
    required this.totalAmount,
    required this.paidAmount,
    required this.pendingAmount,
    required this.documentCount,
  });

  double get collectionRate => totalAmount > 0 ? (paidAmount / totalAmount) * 100 : 0;
  double get outstandingRate => totalAmount > 0 ? (pendingAmount / totalAmount) * 100 : 0;
  bool get hasOutstanding => pendingAmount > 0;
  bool get isFullyPaid => pendingAmount == 0 && totalAmount > 0;
}

/// Currency statistics model
class CurrencyStatistics {
  final int totalDocuments;
  final int totalCustomers;
  final Map<String, int> documentCurrencies;
  final Map<String, int> customerCurrencies;
  final double totalValueUSD;
  final String mostUsedCurrency;
  final DateTime? exchangeRatesLastUpdated;
  final int supportedCurrenciesCount;
  final int activeCurrenciesCount;

  CurrencyStatistics({
    required this.totalDocuments,
    required this.totalCustomers,
    required this.documentCurrencies,
    required this.customerCurrencies,
    required this.totalValueUSD,
    required this.mostUsedCurrency,
    this.exchangeRatesLastUpdated,
    required this.supportedCurrenciesCount,
    required this.activeCurrenciesCount,
  });

  factory CurrencyStatistics.empty() {
    return CurrencyStatistics(
      totalDocuments: 0,
      totalCustomers: 0,
      documentCurrencies: {},
      customerCurrencies: {},
      totalValueUSD: 0,
      mostUsedCurrency: 'USD',
      supportedCurrenciesCount: 0,
      activeCurrenciesCount: 0,
    );
  }

  int get totalCurrenciesUsed => documentCurrencies.length;
  bool get hasMultipleCurrencies => documentCurrencies.length > 1;
  double get currencyDiversification => supportedCurrenciesCount > 0 ? (activeCurrenciesCount / supportedCurrenciesCount) * 100 : 0;
  bool get ratesNeedUpdate => exchangeRatesLastUpdated == null || 
      DateTime.now().difference(exchangeRatesLastUpdated!).inHours > 24;
}

/// Exchange rate history model
class ExchangeRateHistory {
  final DateTime timestamp;
  final Map<String, double> rates;

  ExchangeRateHistory({
    required this.timestamp,
    required this.rates,
  });
}

/// Exchange rate update result
class ExchangeRateUpdateResult {
  final bool success;
  final DateTime? updatedAt;
  final int? ratesCount;
  final String? source;
  final String? error;

  ExchangeRateUpdateResult({
    required this.success,
    this.updatedAt,
    this.ratesCount,
    this.source,
    this.error,
  });
}

/// Currency trend analysis
class CurrencyTrendAnalysis {
  final String currency;
  final CurrencyTrend trend;
  final double changePercent;
  final List<CurrencyDataPoint> dataPoints;
  final double? volatility;
  final double? averageRate;

  CurrencyTrendAnalysis({
    required this.currency,
    required this.trend,
    required this.changePercent,
    required this.dataPoints,
    this.volatility,
    this.averageRate,
  });

  bool get isVolatile => volatility != null && volatility! > 0.05;
  String get trendDescription {
    switch (trend) {
      case CurrencyTrend.rising:
        return 'Rising';
      case CurrencyTrend.falling:
        return 'Falling';
      case CurrencyTrend.stable:
        return 'Stable';
    }
  }
}

/// Currency data point for charts
class CurrencyDataPoint {
  final double value;
  final DateTime timestamp;

  CurrencyDataPoint({
    required this.value,
    required this.timestamp,
  });
}

/// Currency trend enum
enum CurrencyTrend {
  rising,
  falling,
  stable;
}

/// Currency comparison model
class CurrencyComparison {
  final String baseCurrency;
  final Map<String, CurrencyConversion> comparisons;
  final DateTime lastUpdated;

  CurrencyComparison({
    required this.baseCurrency,
    required this.comparisons,
    required this.lastUpdated,
  });

  List<String> get comparedCurrencies => comparisons.keys.toList();
  CurrencyConversion? getComparison(String currency) => comparisons[currency];
  
  List<CurrencyConversion> get risingCurrencies => 
      comparisons.values.where((c) => c.isRising).toList();
  
  List<CurrencyConversion> get fallingCurrencies => 
      comparisons.values.where((c) => c.isFalling).toList();
  
  List<CurrencyConversion> get stableCurrencies => 
      comparisons.values.where((c) => c.isStable).toList();
}