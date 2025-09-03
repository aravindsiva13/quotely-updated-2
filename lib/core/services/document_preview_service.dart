// lib/core/services/document_preview_service.dart - DOCUMENT PREVIEW SERVICE
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../data/models/document.dart';
import '../../data/models/customer.dart';
import '../../data/models/user.dart';
import 'pdf_service.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';

class DocumentPreviewService {
  /// Generate preview data for document
  static Future<DocumentPreview> generatePreview({
    required Document document,
    required Customer customer,
    required User user,
  }) async {
    try {
      // Generate PDF bytes for preview
      final pdfBytes = await PDFService.generateDocumentPDF(
        document: document,
        customer: customer,
        user: user,
      );

      // Calculate preview metrics
      final metrics = _calculatePreviewMetrics(document);
      
      // Generate HTML preview for web display
      final htmlPreview = _generateHTMLPreview(document, customer, user);

      return DocumentPreview(
        documentId: document.id,
        pdfBytes: pdfBytes,
        htmlContent: htmlPreview,
        metrics: metrics,
        customerInfo: PreviewCustomerInfo(
          name: customer.displayName,
          email: customer.email,
          phone: customer.phone,
          address: customer.fullAddress,
        ),
        businessInfo: PreviewBusinessInfo(
          name: user.businessName,
          address: user.settings.businessInfo.fullAddress,
          contact: user.settings.businessInfo.contactInfo,
          logo: user.logoPath,
        ),
        generatedAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to generate document preview: $e');
    }
  }

  /// Generate HTML preview for web display
  static String _generateHTMLPreview(Document document, Customer customer, User user) {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>${document.type} ${document.formattedNumber} Preview</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            font-size: 14px;
            line-height: 1.6;
            color: #333;
            background: #f8f9fa;
            padding: 20px;
        }
        
        .preview-container {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            overflow: hidden;
        }
        
        .preview-header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
            text-align: center;
        }
        
        .preview-header h1 {
            font-size: 28px;
            margin-bottom: 10px;
        }
        
        .preview-header p {
            opacity: 0.9;
            font-size: 16px;
        }
        
        .document-content {
            padding: 30px;
        }
        
        .header-section {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 40px;
            padding-bottom: 20px;
            border-bottom: 3px solid #667eea;
        }
        
        .business-info h2 {
            font-size: 24px;
            color: #667eea;
            margin-bottom: 10px;
        }
        
        .business-info div {
            margin-bottom: 5px;
            color: #666;
        }
        
        .document-info {
            text-align: right;
        }
        
        .document-title {
            font-size: 32px;
            font-weight: bold;
            color: #667eea;
            margin-bottom: 10px;
        }
        
        .document-number {
            font-size: 18px;
            color: #666;
            margin-bottom: 15px;
        }
        
        .status-badge {
            display: inline-block;
            padding: 8px 16px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: bold;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status-draft { background: #f1f3f4; color: #5f6368; }
        .status-sent { background: #fef7e0; color: #f57f17; }
        .status-paid { background: #e8f5e8; color: #2e7d32; }
        .status-overdue { background: #ffebee; color: #c62828; }
        
        .bill-to-section {
            margin-bottom: 30px;
        }
        
        .section-title {
            font-size: 16px;
            font-weight: bold;
            color: #667eea;
            margin-bottom: 15px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .customer-info {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 8px;
            border-left: 4px solid #667eea;
        }
        
        .customer-name {
            font-size: 18px;
            font-weight: bold;
            margin-bottom: 8px;
            color: #333;
        }
        
        .document-details {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .detail-group h4 {
            color: #667eea;
            margin-bottom: 8px;
        }
        
        .items-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 30px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            border-radius: 8px;
            overflow: hidden;
        }
        
        .items-table th {
            background: #667eea;
            color: white;
            padding: 15px;
            text-align: left;
            font-weight: 600;
        }
        
        .items-table th:last-child,
        .items-table td:last-child {
            text-align: right;
        }
        
        .items-table tbody tr:nth-child(even) {
            background: #f8f9fa;
        }
        
        .items-table td {
            padding: 15px;
            border-bottom: 1px solid #e9ecef;
        }
        
        .item-name {
            font-weight: 600;
            color: #333;
        }
        
        .item-description {
            font-size: 12px;
            color: #666;
            margin-top: 4px;
        }
        
        .summary-section {
            display: flex;
            justify-content: flex-end;
            margin-bottom: 30px;
        }
        
        .summary-table {
            min-width: 300px;
            border-collapse: collapse;
        }
        
        .summary-table td {
            padding: 10px 15px;
            border-bottom: 1px solid #e9ecef;
        }
        
        .summary-table .label {
            color: #666;
            font-weight: 500;
        }
        
        .summary-table .amount {
            text-align: right;
            font-weight: 600;
        }
        
        .total-row {
            background: #667eea;
            color: white;
        }
        
        .total-row td {
            font-size: 18px;
            font-weight: bold;
            border-bottom: none;
        }
        
        .notes-section, .terms-section {
            margin-bottom: 30px;
        }
        
        .notes-content, .terms-content {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 8px;
            border-left: 4px solid #667eea;
            white-space: pre-wrap;
        }
        
        .footer {
            margin-top: 40px;
            padding-top: 20px;
            border-top: 2px solid #e9ecef;
            text-align: center;
            color: #666;
            font-size: 12px;
        }
        
        .payment-info {
            background: linear-gradient(135deg, #ffecd2 0%, #fcb69f 100%);
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 30px;
        }
        
        .payment-info h4 {
            color: #8b4513;
            margin-bottom: 10px;
        }
        
        .payment-status {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
        }
        
        .progress-bar {
            background: rgba(255,255,255,0.3);
            border-radius: 10px;
            height: 8px;
            overflow: hidden;
            margin: 10px 0;
        }
        
        .progress-fill {
            background: #28a745;
            height: 100%;
            border-radius: 10px;
            transition: width 0.3s ease;
        }
        
        @media print {
            body { 
                background: white; 
                padding: 0; 
            }
            .preview-container { 
                box-shadow: none; 
                border-radius: 0; 
            }
            .preview-header { 
                background: #667eea !important; 
                -webkit-print-color-adjust: exact; 
            }
        }
    </style>
</head>
<body>
    <div class="preview-container">
        <div class="preview-header">
            <h1>Document Preview</h1>
            <p>Generated on ${AppDateUtils.formatDateTime(DateTime.now())}</p>
        </div>
        
        <div class="document-content">
            <!-- Header Section -->
            <div class="header-section">
                <div class="business-info">
                    <h2>${user.businessName}</h2>
                    ${_formatBusinessAddress(user.settings.businessInfo)}
                    ${_formatBusinessContact(user.settings.businessInfo)}
                </div>
                <div class="document-info">
                    <div class="document-title">${document.type.toUpperCase()}</div>
                    <div class="document-number">${document.formattedNumber}</div>
                    <div class="status-badge status-${document.status.toLowerCase()}">${document.status}</div>
                </div>
            </div>
            
            <!-- Bill To Section -->
            <div class="bill-to-section">
                <div class="section-title">Bill To</div>
                <div class="customer-info">
                    <div class="customer-name">${customer.displayName}</div>
                    ${customer.contactPerson != null && customer.contactPerson != customer.name ? '<div>Attn: ${customer.contactPerson}</div>' : ''}
                    ${_formatCustomerAddress(customer)}
                    ${_formatCustomerContact(customer)}
                </div>
            </div>
            
            <!-- Document Details -->
            <div class="document-details">
                <div class="detail-group">
                    <h4>Document Information</h4>
                    <div><strong>Date:</strong> ${AppDateUtils.formatDate(document.date)}</div>
                    ${document.dueDate != null ? '<div><strong>Due Date:</strong> ${AppDateUtils.formatDate(document.dueDate!)}</div>' : ''}
                    <div><strong>Currency:</strong> ${document.currency} (${document.currencySymbol})</div>
                </div>
                ${_buildPaymentInfo(document)}
            </div>
            
            <!-- Items Table -->
            <table class="items-table">
                <thead>
                    <tr>
                        <th>Description</th>
                        <th style="width: 100px;">Quantity</th>
                        <th style="width: 120px;">Unit Price</th>
                        <th style="width: 120px;">Total</th>
                    </tr>
                </thead>
                <tbody>
                    ${_buildItemRows(document.items, document.currencySymbol)}
                </tbody>
            </table>
            
            <!-- Summary Section -->
            <div class="summary-section">
                <table class="summary-table">
                    <tr>
                        <td class="label">Subtotal:</td>
                        <td class="amount">${CurrencyUtils.formatAmount(document.subtotal, document.currencySymbol)}</td>
                    </tr>
                    ${document.discountAmount > 0 ? '''
                    <tr>
                        <td class="label">Discount:</td>
                        <td class="amount">-${CurrencyUtils.formatAmount(document.discountAmount, document.currencySymbol)}</td>
                    </tr>
                    ''' : ''}
                    ${document.taxAmount > 0 ? '''
                    <tr>
                        <td class="label">Tax:</td>
                        <td class="amount">${CurrencyUtils.formatAmount(document.taxAmount, document.currencySymbol)}</td>
                    </tr>
                    ''' : ''}
                    <tr class="total-row">
                        <td>TOTAL:</td>
                        <td>${CurrencyUtils.formatAmount(document.total, document.currencySymbol)}</td>
                    </tr>
                </table>
            </div>
            
            <!-- Payment Information -->
            ${document.type.toLowerCase() == 'invoice' ? _buildPaymentSection(document) : ''}
            
            <!-- Notes Section -->
            ${document.notes?.isNotEmpty == true ? '''
            <div class="notes-section">
                <div class="section-title">Notes</div>
                <div class="notes-content">${document.notes}</div>
            </div>
            ''' : ''}
            
            <!-- Terms Section -->
            ${document.terms?.isNotEmpty == true ? '''
            <div class="terms-section">
                <div class="section-title">Terms & Conditions</div>
                <div class="terms-content">${document.terms}</div>
            </div>
            ''' : ''}
            
            <!-- Footer -->
            <div class="footer">
                <p>This is a preview of your ${document.type.toLowerCase()}. Generated on ${AppDateUtils.formatDateTime(DateTime.now())}</p>
                ${user.settings.businessInfo.taxId.isNotEmpty ? '<p>Tax ID: ${user.settings.businessInfo.taxId}</p>' : ''}
            </div>
        </div>
    </div>
</body>
</html>
    ''';
  }

  /// Build payment information section for HTML
  static String _buildPaymentInfo(Document document) {
    if (document.paymentStatus == PaymentStatus.pending) return '';
    
    return '''
    <div class="detail-group">
        <h4>Payment Information</h4>
        <div><strong>Status:</strong> ${document.paymentStatus.displayName}</div>
        ${document.paidAmount > 0 ? '<div><strong>Paid:</strong> ${CurrencyUtils.formatAmount(document.paidAmount, document.currencySymbol)}</div>' : ''}
        ${document.remainingAmount > 0 ? '<div><strong>Remaining:</strong> ${CurrencyUtils.formatAmount(document.remainingAmount, document.currencySymbol)}</div>' : ''}
        ${document.lastPaymentDate != null ? '<div><strong>Last Payment:</strong> ${AppDateUtils.formatDate(document.lastPaymentDate!)}</div>' : ''}
    </div>
    ''';
  }

  /// Build payment section for invoices
  static String _buildPaymentSection(Document document) {
    if (document.paymentStatus == PaymentStatus.paid) return '';
    
    final progressPercentage = document.total > 0 ? (document.paidAmount / document.total) * 100 : 0.0;
    
    return '''
    <div class="payment-info">
        <h4>Payment Status</h4>
        <div class="payment-status">
            <span><strong>Paid:</strong> ${CurrencyUtils.formatAmount(document.paidAmount, document.currencySymbol)}</span>
            <span><strong>Remaining:</strong> ${CurrencyUtils.formatAmount(document.remainingAmount, document.currencySymbol)}</span>
        </div>
        <div class="progress-bar">
            <div class="progress-fill" style="width: ${progressPercentage.toStringAsFixed(1)}%"></div>
        </div>
        <div style="text-align: center; font-size: 12px; color: #8b4513;">
            ${progressPercentage.toStringAsFixed(1)}% Paid
        </div>
    </div>
    ''';
  }

  /// Build item rows for HTML table
  static String _buildItemRows(List<DocumentItem> items, String currencySymbol) {
    if (items.isEmpty) {
      return '<tr><td colspan="4" style="text-align: center; color: #999; padding: 30px;">No items found</td></tr>';
    }
    
    return items.map((item) => '''
    <tr>
        <td>
            <div class="item-name">${item.name}</div>
            ${item.description.isNotEmpty ? '<div class="item-description">${item.description}</div>' : ''}
        </td>
        <td>${item.quantity.toStringAsFixed(item.quantity.truncateToDouble() == item.quantity ? 0 : 2)} ${item.unit}</td>
        <td>${CurrencyUtils.formatAmount(item.unitPrice, currencySymbol)}</td>
        <td><strong>${CurrencyUtils.formatAmount(item.total, currencySymbol)}</strong></td>
    </tr>
    ''').join('');
  }

  /// Format business address for HTML
  static String _formatBusinessAddress(BusinessInfo businessInfo) {
    final parts = <String>[];
    if (businessInfo.address.isNotEmpty) parts.add('<div>${businessInfo.address}</div>');
    
    final cityLine = <String>[];
    if (businessInfo.city.isNotEmpty) cityLine.add(businessInfo.city);
    if (businessInfo.state.isNotEmpty) cityLine.add(businessInfo.state);
    if (cityLine.isNotEmpty) {
      String line = cityLine.join(', ');
      if (businessInfo.zipCode.isNotEmpty) line += ' ${businessInfo.zipCode}';
      parts.add('<div>$line</div>');
    }
    
    if (businessInfo.country.isNotEmpty) parts.add('<div>${businessInfo.country}</div>');
    
    return parts.join('');
  }

  /// Format business contact for HTML
  static String _formatBusinessContact(BusinessInfo businessInfo) {
    final parts = <String>[];
    if (businessInfo.phone.isNotEmpty) parts.add('<div>Tel: ${businessInfo.phone}</div>');
    if (businessInfo.email.isNotEmpty) parts.add('<div>Email: ${businessInfo.email}</div>');
    if (businessInfo.website.isNotEmpty) parts.add('<div>Web: ${businessInfo.website}</div>');
    return parts.join('');
  }

  /// Format customer address for HTML
  static String _formatCustomerAddress(Customer customer) {
    final parts = <String>[];
    if (customer.address.isNotEmpty) parts.add('<div>${customer.address}</div>');
    
    final cityLine = <String>[];
    if (customer.city.isNotEmpty) cityLine.add(customer.city);
    if (customer.state.isNotEmpty) cityLine.add(customer.state);
    if (cityLine.isNotEmpty) {
      String line = cityLine.join(', ');
      if (customer.zipCode.isNotEmpty) line += ' ${customer.zipCode}';
      parts.add('<div>$line</div>');
    }
    
    if (customer.country.isNotEmpty) parts.add('<div>${customer.country}</div>');
    
    return parts.join('');
  }

  /// Format customer contact for HTML
  static String _formatCustomerContact(Customer customer) {
    final parts = <String>[];
    if (customer.phone.isNotEmpty) parts.add('<div>Phone: ${customer.phone}</div>');
    if (customer.email.isNotEmpty) parts.add('<div>Email: ${customer.email}</div>');
    return parts.join('');
  }

  /// Calculate preview metrics
  static PreviewMetrics _calculatePreviewMetrics(Document document) {
    return PreviewMetrics(
      totalItems: document.items.length,
      totalQuantity: document.items.fold(0.0, (sum, item) => sum + item.quantity),
      averageItemPrice: document.items.isNotEmpty 
          ? document.items.fold(0.0, (sum, item) => sum + item.unitPrice) / document.items.length
          : 0.0,
      taxPercentage: document.subtotal > 0 ? (document.taxAmount / document.subtotal) * 100 : 0.0,
      discountPercentage: document.subtotal > 0 ? (document.discountAmount / document.subtotal) * 100 : 0.0,
      paymentProgress: document.total > 0 ? (document.paidAmount / document.total) * 100 : 0.0,
    );
  }

  /// Get preview templates
  static List<PreviewTemplate> getAvailableTemplates() {
    return [
      PreviewTemplate(
        id: 'professional',
        name: 'Professional',
        description: 'Clean and professional design with blue accents',
        primaryColor: '#667eea',
        isDefault: true,
      ),
      PreviewTemplate(
        id: 'modern',
        name: 'Modern',
        description: 'Contemporary design with bold typography',
        primaryColor: '#42a5f5',
        isDefault: false,
      ),
      PreviewTemplate(
        id: 'classic',
        name: 'Classic',
        description: 'Traditional business document style',
        primaryColor: '#2e7d32',
        isDefault: false,
      ),
      PreviewTemplate(
        id: 'minimal',
        name: 'Minimal',
        description: 'Clean and simple design with minimal styling',
        primaryColor: '#424242',
        isDefault: false,
      ),
    ];
  }

  /// Apply template to document preview
  static Future<DocumentPreview> applyTemplate({
    required Document document,
    required Customer customer,
    required User user,
    required String templateId,
  }) async {
    // Generate preview with specific template
    final preview = await generatePreview(
      document: document,
      customer: customer,
      user: user,
    );

    final template = getAvailableTemplates().firstWhere(
      (t) => t.id == templateId,
      orElse: () => getAvailableTemplates().first,
    );

    // Apply template colors to HTML content
    final styledHtml = preview.htmlContent.replaceAll('#667eea', template.primaryColor);

    return preview.copyWith(
      htmlContent: styledHtml,
      appliedTemplate: template,
    );
  }
}

/// Document preview data model
class DocumentPreview {
  final String documentId;
  final Uint8List pdfBytes;
  final String htmlContent;
  final PreviewMetrics metrics;
  final PreviewCustomerInfo customerInfo;
  final PreviewBusinessInfo businessInfo;
  final PreviewTemplate? appliedTemplate;
  final DateTime generatedAt;

  DocumentPreview({
    required this.documentId,
    required this.pdfBytes,
    required this.htmlContent,
    required this.metrics,
    required this.customerInfo,
    required this.businessInfo,
    this.appliedTemplate,
    required this.generatedAt,
  });

  DocumentPreview copyWith({
    String? htmlContent,
    PreviewTemplate? appliedTemplate,
  }) {
    return DocumentPreview(
      documentId: documentId,
      pdfBytes: pdfBytes,
      htmlContent: htmlContent ?? this.htmlContent,
      metrics: metrics,
      customerInfo: customerInfo,
      businessInfo: businessInfo,
      appliedTemplate: appliedTemplate ?? this.appliedTemplate,
      generatedAt: generatedAt,
    );
  }
}

/// Preview metrics
class PreviewMetrics {
  final int totalItems;
  final double totalQuantity;
  final double averageItemPrice;
  final double taxPercentage;
  final double discountPercentage;
  final double paymentProgress;

  PreviewMetrics({
    required this.totalItems,
    required this.totalQuantity,
    required this.averageItemPrice,
    required this.taxPercentage,
    required this.discountPercentage,
    required this.paymentProgress,
  });
}

/// Preview customer info
class PreviewCustomerInfo {
  final String name;
  final String email;
  final String phone;
  final String address;

  PreviewCustomerInfo({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
  });
}

/// Preview business info
class PreviewBusinessInfo {
  final String name;
  final String address;
  final String contact;
  final String? logo;

  PreviewBusinessInfo({
    required this.name,
    required this.address,
    required this.contact,
    this.logo,
  });
}

/// Preview template
class PreviewTemplate {
  final String id;
  final String name;
  final String description;
  final String primaryColor;
  final bool isDefault;

  PreviewTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.primaryColor,
    required this.isDefault,
  });
}