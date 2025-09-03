// lib/core/services/document_numbering_service.dart - DOCUMENT NUMBERING SYSTEM
import 'dart:convert';
import '../../data/models/document.dart';
import 'storage_service.dart';

class DocumentNumberingService {
  static const String _numberingConfigKey = 'document_numbering_config';
  
  /// Get next document number based on configuration
  static Future<String> getNextDocumentNumber(String documentType) async {
    try {
      final config = await getNumberingConfig(documentType);
      final nextSequence = await _getNextSequenceNumber(documentType);
      
      return _formatDocumentNumber(config, nextSequence);
    } catch (e) {
      // Fallback to simple numbering
      final nextSequence = await _getNextSequenceNumber(documentType);
      return '${documentType.toUpperCase()}-${nextSequence.toString().padLeft(3, '0')}';
    }
  }

  /// Generate and reserve next document number
  static Future<DocumentNumberResult> generateNextNumber(String documentType) async {
    try {
      final config = await getNumberingConfig(documentType);
      final nextSequence = await _getAndIncrementSequenceNumber(documentType);
      final formattedNumber = _formatDocumentNumber(config, nextSequence);
      
      return DocumentNumberResult(
        success: true,
        number: formattedNumber,
        sequenceNumber: nextSequence,
        prefix: config.prefix,
        suffix: config.suffix,
      );
    } catch (e) {
      return DocumentNumberResult(
        success: false,
        error: 'Failed to generate document number: $e',
      );
    }
  }

  /// Format document number according to configuration
  static String _formatDocumentNumber(DocumentNumberingConfig config, int sequence) {
    final parts = <String>[];
    
    // Add prefix
    if (config.prefix.isNotEmpty) {
      parts.add(config.prefix);
    }
    
    // Add date components if enabled
    if (config.includeDateInNumber) {
      final now = DateTime.now();
      switch (config.dateFormat) {
        case DateFormat.yyyy:
          parts.add(now.year.toString());
          break;
        case DateFormat.yy:
          parts.add(now.year.toString().substring(2));
          break;
        case DateFormat.yyyymm:
          parts.add('${now.year}${now.month.toString().padLeft(2, '0')}');
          break;
        case DateFormat.yymm:
          parts.add('${now.year.toString().substring(2)}${now.month.toString().padLeft(2, '0')}');
          break;
        case DateFormat.mmyyyy:
          parts.add('${now.month.toString().padLeft(2, '0')}${now.year}');
          break;
        case DateFormat.mmyy:
          parts.add('${now.month.toString().padLeft(2, '0')}${now.year.toString().substring(2)}');
          break;
      }
    }
    
    // Add sequence number with padding
    final paddedSequence = sequence.toString().padLeft(config.sequencePadding, '0');
    parts.add(paddedSequence);
    
    // Add suffix
    if (config.suffix.isNotEmpty) {
      parts.add(config.suffix);
    }
    
    // Join with separator
    return parts.join(config.separator);
  }

  /// Get current sequence number for document type
  static Future<int> _getNextSequenceNumber(String documentType) async {
    try {
      final sequences = await _loadSequenceNumbers();
      final key = _getSequenceKey(documentType);
      return (sequences[key] ?? 0) + 1;
    } catch (e) {
      return 1;
    }
  }

  /// Get and increment sequence number (reserves the number)
  static Future<int> _getAndIncrementSequenceNumber(String documentType) async {
    try {
      final sequences = await _loadSequenceNumbers();
      final key = _getSequenceKey(documentType);
      final currentSequence = sequences[key] ?? 0;
      final nextSequence = currentSequence + 1;
      
      // Update and save sequence
      sequences[key] = nextSequence;
      await _saveSequenceNumbers(sequences);
      
      return nextSequence;
    } catch (e) {
      throw Exception('Failed to increment sequence number: $e');
    }
  }

  /// Generate sequence key based on document type and date reset settings
  static String _getSequenceKey(String documentType) async {
    final config = await getNumberingConfig(documentType);
    final now = DateTime.now();
    
    switch (config.resetPeriod) {
      case ResetPeriod.never:
        return documentType.toLowerCase();
      case ResetPeriod.yearly:
        return '${documentType.toLowerCase()}_${now.year}';
      case ResetPeriod.monthly:
        return '${documentType.toLowerCase()}_${now.year}_${now.month}';
      case ResetPeriod.daily:
        return '${documentType.toLowerCase()}_${now.year}_${now.month}_${now.day}';
    }
  }

  /// Load sequence numbers from storage
  static Future<Map<String, int>> _loadSequenceNumbers() async {
    try {
      final data = await StorageService.getData('sequence_numbers');
      if (data != null) {
        return Map<String, int>.from(jsonDecode(data));
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  /// Save sequence numbers to storage
  static Future<void> _saveSequenceNumbers(Map<String, int> sequences) async {
    await StorageService.saveData('sequence_numbers', jsonEncode(sequences));
  }

  /// Get numbering configuration for document type
  static Future<DocumentNumberingConfig> getNumberingConfig(String documentType) async {
    try {
      final configs = await getAllNumberingConfigs();
      return configs[documentType.toLowerCase()] ?? DocumentNumberingConfig.defaultForType(documentType);
    } catch (e) {
      return DocumentNumberingConfig.defaultForType(documentType);
    }
  }

  /// Save numbering configuration for document type
  static Future<void> saveNumberingConfig(String documentType, DocumentNumberingConfig config) async {
    try {
      final configs = await getAllNumberingConfigs();
      configs[documentType.toLowerCase()] = config;
      
      await StorageService.saveData(_numberingConfigKey, jsonEncode(
        configs.map((key, value) => MapEntry(key, value.toJson()))
      ));
    } catch (e) {
      throw Exception('Failed to save numbering configuration: $e');
    }
  }

  /// Get all numbering configurations
  static Future<Map<String, DocumentNumberingConfig>> getAllNumberingConfigs() async {
    try {
      final data = await StorageService.getData(_numberingConfigKey);
      if (data == null) return {};
      
      final Map<String, dynamic> jsonData = jsonDecode(data);
      return jsonData.map((key, value) => 
        MapEntry(key, DocumentNumberingConfig.fromJson(value))
      );
    } catch (e) {
      return {};
    }
  }

  /// Reset sequence numbers for a document type
  static Future<bool> resetSequenceNumber(String documentType, int newStartNumber) async {
    try {
      final sequences = await _loadSequenceNumbers();
      final key = await _getSequenceKey(documentType);
      sequences[key] = newStartNumber - 1; // Subtract 1 because next number will increment
      await _saveSequenceNumbers(sequences);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Preview what the next document number will look like
  static Future<String> previewNextNumber(String documentType, DocumentNumberingConfig config) async {
    try {
      final nextSequence = await _getNextSequenceNumber(documentType);
      return _formatDocumentNumber(config, nextSequence);
    } catch (e) {
      return _formatDocumentNumber(config, 1);
    }
  }

  /// Validate document number format
  static bool isValidDocumentNumber(String number) {
    if (number.isEmpty) return false;
    
    // Check for invalid characters
    final invalidChars = RegExp(r'[<>:"/\\|?*]');
    if (invalidChars.hasMatch(number)) return false;
    
    // Check length
    if (number.length > 50) return false;
    
    return true;
  }

  /// Check if document number is unique
  static Future<bool> isDocumentNumberUnique(String number, [String? excludeDocumentId]) async {
    try {
      final documents = await StorageService.getAllDocuments();
      return !documents.any((doc) => 
        doc.formattedNumber.toLowerCase() == number.toLowerCase() && 
        doc.id != excludeDocumentId
      );
    } catch (e) {
      return true; // Assume unique if we can't check
    }
  }

  /// Get document numbering statistics
  static Future<NumberingStats> getNumberingStatistics() async {
    try {
      final sequences = await _loadSequenceNumbers();
      final configs = await getAllNumberingConfigs();
      
      final stats = <String, int>{};
      for (final entry in sequences.entries) {
        final parts = entry.key.split('_');
        final documentType = parts[0];
        stats[documentType] = (stats[documentType] ?? 0) + entry.value;
      }
      
      return NumberingStats(
        totalConfigurations: configs.length,
        totalSequences: sequences.length,
        sequencesByType: stats,
        lastUpdated: DateTime.now(),
      );
    } catch (e) {
      return NumberingStats.empty();
    }
  }

  /// Import numbering configuration from JSON
  static Future<bool> importConfiguration(Map<String, dynamic> configJson) async {
    try {
      final configs = <String, DocumentNumberingConfig>{};
      
      for (final entry in configJson.entries) {
        if (entry.value is Map<String, dynamic>) {
          configs[entry.key] = DocumentNumberingConfig.fromJson(entry.value);
        }
      }
      
      // Validate configurations
      for (final config in configs.values) {
        if (!_isValidConfig(config)) {
          throw Exception('Invalid configuration detected');
        }
      }
      
      // Save configurations
      await StorageService.saveData(_numberingConfigKey, jsonEncode(
        configs.map((key, value) => MapEntry(key, value.toJson()))
      ));
      
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Export numbering configuration to JSON
  static Future<Map<String, dynamic>> exportConfiguration() async {
    try {
      final configs = await getAllNumberingConfigs();
      return configs.map((key, value) => MapEntry(key, value.toJson()));
    } catch (e) {
      return {};
    }
  }

  /// Validate configuration
  static bool _isValidConfig(DocumentNumberingConfig config) {
    // Check separator length
    if (config.separator.length > 3) return false;
    
    // Check padding range
    if (config.sequencePadding < 1 || config.sequencePadding > 10) return false;
    
    // Check prefix/suffix length
    if (config.prefix.length > 10 || config.suffix.length > 10) return false;
    
    return true;
  }
}

/// Document numbering configuration
class DocumentNumberingConfig {
  final String prefix;
  final String suffix;
  final String separator;
  final int sequencePadding;
  final bool includeDateInNumber;
  final DateFormat dateFormat;
  final ResetPeriod resetPeriod;
  final int startNumber;

  DocumentNumberingConfig({
    this.prefix = '',
    this.suffix = '',
    this.separator = '-',
    this.sequencePadding = 3,
    this.includeDateInNumber = false,
    this.dateFormat = DateFormat.yyyy,
    this.resetPeriod = ResetPeriod.never,
    this.startNumber = 1,
  });

  factory DocumentNumberingConfig.fromJson(Map<String, dynamic> json) {
    return DocumentNumberingConfig(
      prefix: json['prefix'] ?? '',
      suffix: json['suffix'] ?? '',
      separator: json['separator'] ?? '-',
      sequencePadding: json['sequence_padding'] ?? 3,
      includeDateInNumber: json['include_date_in_number'] ?? false,
      dateFormat: DateFormat.values.firstWhere(
        (e) => e.toString().split('.').last == (json['date_format'] ?? 'yyyy'),
        orElse: () => DateFormat.yyyy,
      ),
      resetPeriod: ResetPeriod.values.firstWhere(
        (e) => e.toString().split('.').last == (json['reset_period'] ?? 'never'),
        orElse: () => ResetPeriod.never,
      ),
      startNumber: json['start_number'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prefix': prefix,
      'suffix': suffix,
      'separator': separator,
      'sequence_padding': sequencePadding,
      'include_date_in_number': includeDateInNumber,
      'date_format': dateFormat.toString().split('.').last,
      'reset_period': resetPeriod.toString().split('.').last,
      'start_number': startNumber,
    };
  }

  /// Create default configuration for document type
  factory DocumentNumberingConfig.defaultForType(String documentType) {
    switch (documentType.toLowerCase()) {
      case 'quote':
        return DocumentNumberingConfig(prefix: 'QUO', sequencePadding: 3);
      case 'invoice':
        return DocumentNumberingConfig(prefix: 'INV', sequencePadding: 4);
      case 'receipt':
        return DocumentNumberingConfig(prefix: 'REC', sequencePadding: 4);
      case 'estimate':
        return DocumentNumberingConfig(prefix: 'EST', sequencePadding: 3);
      case 'proforma':
        return DocumentNumberingConfig(prefix: 'PRO', sequencePadding: 3);
      default:
        return DocumentNumberingConfig(prefix: documentType.substring(0, 3).toUpperCase());
    }
  }

  DocumentNumberingConfig copyWith({
    String? prefix,
    String? suffix,
    String? separator,
    int? sequencePadding,
    bool? includeDateInNumber,
    DateFormat? dateFormat,
    ResetPeriod? resetPeriod,
    int? startNumber,
  }) {
    return DocumentNumberingConfig(
      prefix: prefix ?? this.prefix,
      suffix: suffix ?? this.suffix,
      separator: separator ?? this.separator,
      sequencePadding: sequencePadding ?? this.sequencePadding,
      includeDateInNumber: includeDateInNumber ?? this.includeDateInNumber,
      dateFormat: dateFormat ?? this.dateFormat,
      resetPeriod: resetPeriod ?? this.resetPeriod,
      startNumber: startNumber ?? this.startNumber,
    );
  }

  /// Preview format with example number
  String get previewFormat {
    final parts = <String>[];
    
    if (prefix.isNotEmpty) parts.add(prefix);
    if (includeDateInNumber) parts.add('[DATE]');
    parts.add('[${sequencePadding.toString().padLeft(sequencePadding, '#')}]');
    if (suffix.isNotEmpty) parts.add(suffix);
    
    return parts.join(separator);
  }
}

/// Date format options for document numbering
enum DateFormat {
  yyyy,    // 2024
  yy,      // 24
  yyyymm,  // 202401
  yymm,    // 2401
  mmyyyy,  // 012024
  mmyy;    // 0124

  String get displayName {
    switch (this) {
      case DateFormat.yyyy:
        return 'Year (2024)';
      case DateFormat.yy:
        return 'Year (24)';
      case DateFormat.yyyymm:
        return 'Year-Month (202401)';
      case DateFormat.yymm:
        return 'Year-Month (2401)';
      case DateFormat.mmyyyy:
        return 'Month-Year (012024)';
      case DateFormat.mmyy:
        return 'Month-Year (0124)';
    }
  }
}

/// Reset period options
enum ResetPeriod {
  never,
  yearly,
  monthly,
  daily;

  String get displayName {
    switch (this) {
      case ResetPeriod.never:
        return 'Never';
      case ResetPeriod.yearly:
        return 'Yearly';
      case ResetPeriod.monthly:
        return 'Monthly';
      case ResetPeriod.daily:
        return 'Daily';
    }
  }
}

/// Result of document number generation
class DocumentNumberResult {
  final bool success;
  final String? number;
  final int? sequenceNumber;
  final String? prefix;
  final String? suffix;
  final String? error;

  DocumentNumberResult({
    required this.success,
    this.number,
    this.sequenceNumber,
    this.prefix,
    this.suffix,
    this.error,
  });
}

/// Numbering statistics
class NumberingStats {
  final int totalConfigurations;
  final int totalSequences;
  final Map<String, int> sequencesByType;
  final DateTime lastUpdated;

  NumberingStats({
    required this.totalConfigurations,
    required this.totalSequences,
    required this.sequencesByType,
    required this.lastUpdated,
  });

  factory NumberingStats.empty() {
    return NumberingStats(
      totalConfigurations: 0,
      totalSequences: 0,
      sequencesByType: {},
      lastUpdated: DateTime.now(),
    );
  }
}