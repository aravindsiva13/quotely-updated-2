// // data/models/document.dart
// class Document {
//   final String id;
//   final String type;
//   final String number;
//   final String customerId;
//   final DateTime date;
//   final DateTime? dueDate;
//   final String status;
//   final String currency;
//   final String currencySymbol;
//   final List<DocumentItem> items;
//   final double subtotal;
//   final double taxAmount;
//   final double discountAmount;
//   final double total;
//   final String? notes;
//   final String? terms;
//   final DateTime createdAt;
//   final DateTime? updatedAt;

//   Document({
//     required this.id,
//     required this.type,
//     required this.number,
//     required this.customerId,
//     required this.date,
//     this.dueDate,
//     required this.status,
//     required this.currency,
//     required this.currencySymbol,
//     this.items = const [],
//     required this.subtotal,
//     required this.taxAmount,
//     this.discountAmount = 0.0,
//     required this.total,
//     this.notes,
//     this.terms,
//     required this.createdAt,
//     this.updatedAt,
//   });

//   factory Document.fromJson(Map<String, dynamic> json) {
//     return Document(
//       id: json['id'],
//       type: json['type'],
//       number: json['number'],
//       customerId: json['customer_id'],
//       date: DateTime.fromMillisecondsSinceEpoch(json['date']),
//       dueDate: json['due_date'] != null 
//         ? DateTime.fromMillisecondsSinceEpoch(json['due_date'])
//         : null,
//       status: json['status'],
//       currency: json['currency'],
//       currencySymbol: json['currency_symbol'],
//       items: json['items'] != null 
//         ? (json['items'] as List).map((item) => DocumentItem.fromJson(item)).toList()
//         : [],
//       subtotal: (json['subtotal'] ?? 0.0).toDouble(),
//       taxAmount: (json['tax_amount'] ?? 0.0).toDouble(),
//       discountAmount: (json['discount_amount'] ?? 0.0).toDouble(),
//       total: (json['total'] ?? 0.0).toDouble(),
//       notes: json['notes'],
//       terms: json['terms'],
//       createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at']),
//       updatedAt: json['updated_at'] != null 
//         ? DateTime.fromMillisecondsSinceEpoch(json['updated_at'])
//         : null,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'type': type,
//       'number': number,
//       'customer_id': customerId,
//       'date': date.millisecondsSinceEpoch,
//       'due_date': dueDate?.millisecondsSinceEpoch,
//       'status': status,
//       'currency': currency,
//       'currency_symbol': currencySymbol,
//       'items': items.map((item) => item.toJson()).toList(),
//       'subtotal': subtotal,
//       'tax_amount': taxAmount,
//       'discount_amount': discountAmount,
//       'total': total,
//       'notes': notes,
//       'terms': terms,
//       'created_at': createdAt.millisecondsSinceEpoch,
//       'updated_at': updatedAt?.millisecondsSinceEpoch,
//     };
//   }

//   Document copyWith({
//     String? id,
//     String? type,
//     String? number,
//     String? customerId,
//     DateTime? date,
//     DateTime? dueDate,
//     String? status,
//     String? currency,
//     String? currencySymbol,
//     List<DocumentItem>? items,
//     double? subtotal,
//     double? taxAmount,
//     double? discountAmount,
//     double? total,
//     String? notes,
//     String? terms,
//     DateTime? createdAt,
//     DateTime? updatedAt,
//   }) {
//     return Document(
//       id: id ?? this.id,
//       type: type ?? this.type,
//       number: number ?? this.number,
//       customerId: customerId ?? this.customerId,
//       date: date ?? this.date,
//       dueDate: dueDate ?? this.dueDate,
//       status: status ?? this.status,
//       currency: currency ?? this.currency,
//       currencySymbol: currencySymbol ?? this.currencySymbol,
//       items: items ?? this.items,
//       subtotal: subtotal ?? this.subtotal,
//       taxAmount: taxAmount ?? this.taxAmount,
//       discountAmount: discountAmount ?? this.discountAmount,
//       total: total ?? this.total,
//       notes: notes ?? this.notes,
//       terms: terms ?? this.terms,
//       createdAt: createdAt ?? this.createdAt,
//       updatedAt: updatedAt ?? this.updatedAt,
//     );
//   }
// }

// class DocumentItem {
//   final String id;
//   final String documentId;
//   final String itemId;
//   final String name;
//   final String description;
//   final double quantity;
//   final double unitPrice;
//   final double discount;
//   final double taxRate;
//   final double total;
//   final String unit;

//   DocumentItem({
//     required this.id,
//     required this.documentId,
//     required this.itemId,
//     required this.name,
//     this.description = '',
//     required this.quantity,
//     required this.unitPrice,
//     this.discount = 0.0,
//     this.taxRate = 0.0,
//     required this.total,
//     this.unit = 'pcs',
//   });

//   factory DocumentItem.fromJson(Map<String, dynamic> json) {
//     return DocumentItem(
//       id: json['id'],
//       documentId: json['document_id'],
//       itemId: json['item_id'],
//       name: json['name'],
//       description: json['description'] ?? '',
//       quantity: (json['quantity'] ?? 1.0).toDouble(),
//       unitPrice: (json['unit_price'] ?? 0.0).toDouble(),
//       discount: (json['discount'] ?? 0.0).toDouble(),
//       taxRate: (json['tax_rate'] ?? 0.0).toDouble(),
//       total: (json['total'] ?? 0.0).toDouble(),
//       unit: json['unit'] ?? 'pcs',
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'document_id': documentId,
//       'item_id': itemId,
//       'name': name,
//       'description': description,
//       'quantity': quantity,
//       'unit_price': unitPrice,
//       'discount': discount,
//       'tax_rate': taxRate,
//       'total': total,
//       'unit': unit,
//     };
//   }

//   DocumentItem copyWith({
//     String? id,
//     String? documentId,
//     String? itemId,
//     String? name,
//     String? description,
//     double? quantity,
//     double? unitPrice,
//     double? discount,
//     double? taxRate,
//     double? total,
//     String? unit,
//   }) {
//     return DocumentItem(
//       id: id ?? this.id,
//       documentId: documentId ?? this.documentId,
//       itemId: itemId ?? this.itemId,
//       name: name ?? this.name,
//       description: description ?? this.description,
//       quantity: quantity ?? this.quantity,
//       unitPrice: unitPrice ?? this.unitPrice,
//       discount: discount ?? this.discount,
//       taxRate: taxRate ?? this.taxRate,
//       total: total ?? this.total,
//       unit: unit ?? this.unit,
//     );
//   }
// }


//2


// lib/data/models/document.dart - ENHANCED WITH PAYMENT TRACKING
import 'dart:convert';

class Document {
  final String id;
  final String type;
  final String number;
  final String customerId;
  final DateTime date;
  final DateTime? dueDate;
  final String status;
  final String currency;
  final String currencySymbol;
  final List<DocumentItem> items;
  final double subtotal;
  final double taxAmount;
  final double discountAmount;
  final double total;
  final String? notes;
  final String? terms;
  final DateTime createdAt;
  final DateTime? updatedAt;
  
  // Payment Tracking Fields
  final PaymentStatus paymentStatus;
  final double paidAmount;
  final double remainingAmount;
  final List<PaymentRecord> payments;
  final DateTime? lastPaymentDate;
  
  // Document Numbering Fields
  final String? prefix;
  final String? suffix;
  final int sequenceNumber;
  
  // Template & Preview Fields
  final String templateId;
  final Map<String, dynamic> templateSettings;

  Document({
    required this.id,
    required this.type,
    required this.number,
    required this.customerId,
    required this.date,
    this.dueDate,
    required this.status,
    required this.currency,
    required this.currencySymbol,
    this.items = const [],
    required this.subtotal,
    required this.taxAmount,
    this.discountAmount = 0.0,
    required this.total,
    this.notes,
    this.terms,
    required this.createdAt,
    this.updatedAt,
    this.paymentStatus = PaymentStatus.pending,
    this.paidAmount = 0.0,
    double? remainingAmount,
    this.payments = const [],
    this.lastPaymentDate,
    this.prefix,
    this.suffix,
    this.sequenceNumber = 1,
    this.templateId = 'default',
    this.templateSettings = const {},
  }) : remainingAmount = remainingAmount ?? (total - paidAmount);

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      number: json['number'] ?? '',
      customerId: json['customer_id'] ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(json['date'] ?? 0),
      dueDate: json['due_date'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(json['due_date'])
        : null,
      status: json['status'] ?? 'Draft',
      currency: json['currency'] ?? 'USD',
      currencySymbol: json['currency_symbol'] ?? '\$',
      items: json['items'] != null 
        ? (json['items'] as List).map((item) => DocumentItem.fromJson(item)).toList()
        : [],
      subtotal: (json['subtotal'] ?? 0.0).toDouble(),
      taxAmount: (json['tax_amount'] ?? 0.0).toDouble(),
      discountAmount: (json['discount_amount'] ?? 0.0).toDouble(),
      total: (json['total'] ?? 0.0).toDouble(),
      notes: json['notes'],
      terms: json['terms'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at'] ?? DateTime.now().millisecondsSinceEpoch),
      updatedAt: json['updated_at'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(json['updated_at'])
        : null,
      // Payment tracking
      paymentStatus: PaymentStatus.fromString(json['payment_status'] ?? 'pending'),
      paidAmount: (json['paid_amount'] ?? 0.0).toDouble(),
      remainingAmount: (json['remaining_amount'] ?? 0.0).toDouble(),
      payments: json['payments'] != null 
        ? (json['payments'] as List).map((p) => PaymentRecord.fromJson(p)).toList()
        : [],
      lastPaymentDate: json['last_payment_date'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(json['last_payment_date'])
        : null,
      // Document numbering
      prefix: json['prefix'],
      suffix: json['suffix'],
      sequenceNumber: json['sequence_number'] ?? 1,
      // Template settings
      templateId: json['template_id'] ?? 'default',
      templateSettings: json['template_settings'] != null 
        ? Map<String, dynamic>.from(json['template_settings'])
        : {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'number': number,
      'customer_id': customerId,
      'date': date.millisecondsSinceEpoch,
      'due_date': dueDate?.millisecondsSinceEpoch,
      'status': status,
      'currency': currency,
      'currency_symbol': currencySymbol,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'tax_amount': taxAmount,
      'discount_amount': discountAmount,
      'total': total,
      'notes': notes,
      'terms': terms,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt?.millisecondsSinceEpoch,
      // Payment tracking
      'payment_status': paymentStatus.toString(),
      'paid_amount': paidAmount,
      'remaining_amount': remainingAmount,
      'payments': payments.map((p) => p.toJson()).toList(),
      'last_payment_date': lastPaymentDate?.millisecondsSinceEpoch,
      // Document numbering
      'prefix': prefix,
      'suffix': suffix,
      'sequence_number': sequenceNumber,
      // Template settings
      'template_id': templateId,
      'template_settings': templateSettings,
    };
  }

  Document copyWith({
    String? id,
    String? type,
    String? number,
    String? customerId,
    DateTime? date,
    DateTime? dueDate,
    String? status,
    String? currency,
    String? currencySymbol,
    List<DocumentItem>? items,
    double? subtotal,
    double? taxAmount,
    double? discountAmount,
    double? total,
    String? notes,
    String? terms,
    DateTime? createdAt,
    DateTime? updatedAt,
    PaymentStatus? paymentStatus,
    double? paidAmount,
    double? remainingAmount,
    List<PaymentRecord>? payments,
    DateTime? lastPaymentDate,
    String? prefix,
    String? suffix,
    int? sequenceNumber,
    String? templateId,
    Map<String, dynamic>? templateSettings,
  }) {
    return Document(
      id: id ?? this.id,
      type: type ?? this.type,
      number: number ?? this.number,
      customerId: customerId ?? this.customerId,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      currency: currency ?? this.currency,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      taxAmount: taxAmount ?? this.taxAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      total: total ?? this.total,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paidAmount: paidAmount ?? this.paidAmount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      payments: payments ?? this.payments,
      lastPaymentDate: lastPaymentDate ?? this.lastPaymentDate,
      prefix: prefix ?? this.prefix,
      suffix: suffix ?? this.suffix,
      sequenceNumber: sequenceNumber ?? this.sequenceNumber,
      templateId: templateId ?? this.templateId,
      templateSettings: templateSettings ?? this.templateSettings,
    );
  }

  // Helper methods
  bool get isOverdue => dueDate != null && DateTime.now().isAfter(dueDate!) && paymentStatus != PaymentStatus.paid;
  bool get isPaid => paymentStatus == PaymentStatus.paid;
  bool get isPartiallyPaid => paymentStatus == PaymentStatus.partiallyPaid;
  bool get isPending => paymentStatus == PaymentStatus.pending;
  double get paymentProgress => total > 0 ? (paidAmount / total) : 0.0;
  
  String get formattedNumber {
    String formatted = number;
    if (prefix != null && prefix!.isNotEmpty) {
      formatted = '$prefix-$formatted';
    }
    if (suffix != null && suffix!.isNotEmpty) {
      formatted = '$formatted-$suffix';
    }
    return formatted;
  }
}

class DocumentItem {
  final String id;
  final String documentId;
  final String itemId;
  final String name;
  final String description;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double total;
  final double taxRate;

  DocumentItem({
    required this.id,
    required this.documentId,
    required this.itemId,
    required this.name,
    this.description = '',
    required this.quantity,
    this.unit = 'pcs',
    required this.unitPrice,
    required this.total,
    this.taxRate = 0.0,
  });

  factory DocumentItem.fromJson(Map<String, dynamic> json) {
    return DocumentItem(
      id: json['id'] ?? '',
      documentId: json['document_id'] ?? '',
      itemId: json['item_id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      quantity: (json['quantity'] ?? 1.0).toDouble(),
      unit: json['unit'] ?? 'pcs',
      unitPrice: (json['unit_price'] ?? 0.0).toDouble(),
      total: (json['total'] ?? 0.0).toDouble(),
      taxRate: (json['tax_rate'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'document_id': documentId,
      'item_id': itemId,
      'name': name,
      'description': description,
      'quantity': quantity,
      'unit': unit,
      'unit_price': unitPrice,
      'total': total,
      'tax_rate': taxRate,
    };
  }

  DocumentItem copyWith({
    String? id,
    String? documentId,
    String? itemId,
    String? name,
    String? description,
    double? quantity,
    String? unit,
    double? unitPrice,
    double? total,
    double? taxRate,
  }) {
    return DocumentItem(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      total: total ?? this.total,
      taxRate: taxRate ?? this.taxRate,
    );
  }
}

// Payment Status Enum
enum PaymentStatus {
  pending,
  partiallyPaid,
  paid,
  overdue;

  static PaymentStatus fromString(String status) {
    return PaymentStatus.values.firstWhere(
      (e) => e.toString().split('.').last == status,
      orElse: () => PaymentStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.partiallyPaid:
        return 'Partially Paid';
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.overdue:
        return 'Overdue';
    }
  }

  @override
  String toString() => name;
}

// Payment Record Model
class PaymentRecord {
  final String id;
  final String documentId;
  final double amount;
  final DateTime date;
  final String method;
  final String? reference;
  final String? notes;
  final DateTime createdAt;

  PaymentRecord({
    required this.id,
    required this.documentId,
    required this.amount,
    required this.date,
    required this.method,
    this.reference,
    this.notes,
    required this.createdAt,
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: json['id'] ?? '',
      documentId: json['document_id'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      date: DateTime.fromMillisecondsSinceEpoch(json['date'] ?? 0),
      method: json['method'] ?? '',
      reference: json['reference'],
      notes: json['notes'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'document_id': documentId,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
      'method': method,
      'reference': reference,
      'notes': notes,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }
}