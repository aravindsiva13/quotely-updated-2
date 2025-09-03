// // core/services/pdf_service.dart - COMPLETE IMPLEMENTATION
// import 'dart:io';
// import 'dart:typed_data';
// import 'package:flutter/services.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:share_plus/share_plus.dart';
// import '../utils/currency_utils.dart';
// import '../utils/date_utils.dart';
// import '../../data/models/document.dart';
// import '../../data/models/customer.dart';
// import '../../data/models/user.dart';

// class PDFService {
//   static const String _pdfTemplate = '''
// <!DOCTYPE html>
// <html>
// <head>
//     <meta charset="utf-8">
//     <title>{{DOCUMENT_TYPE}} {{DOCUMENT_NUMBER}}</title>
//     <style>
//         * {
//             margin: 0;
//             padding: 0;
//             box-sizing: border-box;
//         }
        
//         body {
//             font-family: 'Arial', sans-serif;
//             font-size: 12px;
//             line-height: 1.4;
//             color: #333;
//             background: white;
//         }
        
//         .container {
//             max-width: 800px;
//             margin: 0 auto;
//             padding: 40px;
//         }
        
//         .header {
//             display: flex;
//             justify-content: space-between;
//             align-items: flex-start;
//             margin-bottom: 40px;
//             padding-bottom: 20px;
//             border-bottom: 2px solid #2563EB;
//         }
        
//         .logo-section {
//             flex: 1;
//         }
        
//         .document-info {
//             text-align: right;
//             flex: 1;
//         }
        
//         .document-title {
//             font-size: 28px;
//             font-weight: bold;
//             color: #2563EB;
//             margin-bottom: 5px;
//         }
        
//         .document-number {
//             font-size: 16px;
//             color: #666;
//             margin-bottom: 10px;
//         }
        
//         .status {
//             display: inline-block;
//             padding: 4px 12px;
//             border-radius: 12px;
//             font-size: 11px;
//             font-weight: bold;
//             text-transform: uppercase;
//         }
        
//         .status.draft { background: #F3F4F6; color: #6B7280; }
//         .status.sent { background: #FEF3C7; color: #D97706; }
//         .status.paid { background: #D1FAE5; color: #059669; }
//         .status.overdue { background: #FEE2E2; color: #DC2626; }
        
//         .parties {
//             display: flex;
//             justify-content: space-between;
//             margin-bottom: 40px;
//         }
        
//         .party {
//             flex: 1;
//             margin-right: 40px;
//         }
        
//         .party:last-child {
//             margin-right: 0;
//         }
        
//         .party-title {
//             font-size: 14px;
//             font-weight: bold;
//             color: #2563EB;
//             margin-bottom: 10px;
//             text-transform: uppercase;
//         }
        
//         .party-info {
//             line-height: 1.6;
//         }
        
//         .company-name {
//             font-size: 16px;
//             font-weight: bold;
//             margin-bottom: 5px;
//         }
        
//         .dates {
//             display: flex;
//             justify-content: space-between;
//             margin-bottom: 30px;
//             background: #F9FAFB;
//             padding: 15px;
//             border-radius: 8px;
//         }
        
//         .date-item {
//             text-align: center;
//         }
        
//         .date-label {
//             font-size: 11px;
//             color: #6B7280;
//             text-transform: uppercase;
//             margin-bottom: 5px;
//         }
        
//         .date-value {
//             font-size: 14px;
//             font-weight: bold;
//             color: #111827;
//         }
        
//         .items-table {
//             width: 100%;
//             border-collapse: collapse;
//             margin-bottom: 30px;
//         }
        
//         .items-table th,
//         .items-table td {
//             padding: 12px;
//             text-align: left;
//             border-bottom: 1px solid #E5E7EB;
//         }
        
//         .items-table th {
//             background: #F9FAFB;
//             font-weight: bold;
//             color: #374151;
//             text-transform: uppercase;
//             font-size: 11px;
//         }
        
//         .items-table td {
//             font-size: 12px;
//         }
        
//         .text-right {
//             text-align: right;
//         }
        
//         .text-center {
//             text-align: center;
//         }
        
//         .item-description {
//             color: #6B7280;
//             font-size: 11px;
//             margin-top: 2px;
//         }
        
//         .summary {
//             margin-left: auto;
//             width: 300px;
//         }
        
//         .summary-table {
//             width: 100%;
//             border-collapse: collapse;
//         }
        
//         .summary-table td {
//             padding: 8px 12px;
//             border-bottom: 1px solid #F3F4F6;
//         }
        
//         .summary-table .label {
//             color: #6B7280;
//             font-weight: normal;
//         }
        
//         .summary-table .amount {
//             text-align: right;
//             font-weight: bold;
//         }
        
//         .total-row {
//             background: #F9FAFB;
//             border-top: 2px solid #2563EB;
//         }
        
//         .total-row td {
//             font-size: 16px;
//             font-weight: bold;
//             color: #2563EB;
//         }
        
//         .notes-section {
//             margin-top: 40px;
//             padding-top: 20px;
//             border-top: 1px solid #E5E7EB;
//         }
        
//         .section-title {
//             font-size: 14px;
//             font-weight: bold;
//             color: #2563EB;
//             margin-bottom: 10px;
//             text-transform: uppercase;
//         }
        
//         .notes-content {
//             background: #F9FAFB;
//             padding: 15px;
//             border-radius: 8px;
//             border-left: 4px solid #2563EB;
//             line-height: 1.6;
//         }
        
//         .footer {
//             margin-top: 40px;
//             padding-top: 20px;
//             border-top: 1px solid #E5E7EB;
//             text-align: center;
//             color: #6B7280;
//             font-size: 11px;
//         }
        
//         @media print {
//             body { margin: 0; }
//             .container { padding: 20px; }
//         }
//     </style>
// </head>
// <body>
//     <div class="container">
//         <!-- Header Section -->
//         <div class="header">
//             <div class="logo-section">
//                 <div class="company-name">{{BUSINESS_NAME}}</div>
//                 <div>{{BUSINESS_ADDRESS}}</div>
//                 <div>{{BUSINESS_CONTACT}}</div>
//             </div>
//             <div class="document-info">
//                 <div class="document-title">{{DOCUMENT_TYPE}}</div>
//                 <div class="document-number">{{DOCUMENT_NUMBER}}</div>
//                 <div class="status {{STATUS_CLASS}}">{{STATUS}}</div>
//             </div>
//         </div>
        
//         <!-- Parties Section -->
//         <div class="parties">
//             <div class="party">
//                 <div class="party-title">From</div>
//                 <div class="party-info">
//                     <div class="company-name">{{FROM_NAME}}</div>
//                     <div>{{FROM_ADDRESS}}</div>
//                     <div>{{FROM_CITY_STATE_ZIP}}</div>
//                     <div>{{FROM_COUNTRY}}</div>
//                     {{FROM_CONTACT}}
//                 </div>
//             </div>
//             <div class="party">
//                 <div class="party-title">To</div>
//                 <div class="party-info">
//                     <div class="company-name">{{TO_NAME}}</div>
//                     <div>{{TO_ADDRESS}}</div>
//                     <div>{{TO_CITY_STATE_ZIP}}</div>
//                     <div>{{TO_COUNTRY}}</div>
//                     {{TO_CONTACT}}
//                 </div>
//             </div>
//         </div>
        
//         <!-- Dates Section -->
//         <div class="dates">
//             <div class="date-item">
//                 <div class="date-label">{{DATE_LABEL}}</div>
//                 <div class="date-value">{{DOCUMENT_DATE}}</div>
//             </div>
//             {{DUE_DATE_SECTION}}
//         </div>
        
//         <!-- Items Table -->
//         <table class="items-table">
//             <thead>
//                 <tr>
//                     <th style="width: 50%;">Description</th>
//                     <th style="width: 15%;" class="text-center">Qty</th>
//                     <th style="width: 15%;" class="text-right">Rate</th>
//                     <th style="width: 20%;" class="text-right">Amount</th>
//                 </tr>
//             </thead>
//             <tbody>
//                 {{ITEMS_ROWS}}
//             </tbody>
//         </table>
        
//         <!-- Summary -->
//         <div class="summary">
//             <table class="summary-table">
//                 <tr>
//                     <td class="label">Subtotal</td>
//                     <td class="amount">{{SUBTOTAL}}</td>
//                 </tr>
//                 {{DISCOUNT_ROW}}
//                 <tr>
//                     <td class="label">Tax</td>
//                     <td class="amount">{{TAX_AMOUNT}}</td>
//                 </tr>
//                 <tr class="total-row">
//                     <td class="label">Total</td>
//                     <td class="amount">{{TOTAL_AMOUNT}}</td>
//                 </tr>
//             </table>
//         </div>
        
//         <!-- Notes and Terms -->
//         {{NOTES_SECTION}}
//         {{TERMS_SECTION}}
        
//         <!-- Footer -->
//         <div class="footer">
//             <div>Generated on {{GENERATED_DATE}} by Quotation Maker</div>
//             {{BUSINESS_FOOTER}}
//         </div>
//     </div>
// </body>
// </html>
// ''';

//   /// Generates a PDF for the given document - Returns HTML as bytes for now
//   static Future<Uint8List> generateDocumentPDF({
//     required Document document,
//     required Customer customer,
//     required User user,
//   }) async {
//     try {
//       // Generate HTML content
//       final html = _generateHTMLContent(
//         document: document,
//         customer: customer,
//         user: user,
//       );
      
//       // Convert HTML to bytes
//       // In a real implementation, you would use a PDF library here
//       // For now, we'll return HTML as UTF-8 bytes
//       return Uint8List.fromList(html.codeUnits);
      
//     } catch (e) {
//       throw Exception('Failed to generate PDF: $e');
//     }
//   }

//   /// Generates HTML content for the document
//   static String _generateHTMLContent({
//     required Document document,
//     required Customer customer,
//     required User user,
//   }) {
//     final businessInfo = user.settings.businessInfo;
    
//     String html = _pdfTemplate;
    
//     // Replace document info
//     html = html.replaceAll('{{DOCUMENT_TYPE}}', document.type.toUpperCase());
//     html = html.replaceAll('{{DOCUMENT_NUMBER}}', document.number);
//     html = html.replaceAll('{{STATUS}}', document.status);
//     html = html.replaceAll('{{STATUS_CLASS}}', document.status.toLowerCase());
    
//     // Replace business info
//     html = html.replaceAll('{{BUSINESS_NAME}}', user.businessName);
//     html = html.replaceAll('{{BUSINESS_ADDRESS}}', _formatBusinessAddress(businessInfo));
//     html = html.replaceAll('{{BUSINESS_CONTACT}}', _formatBusinessContact(businessInfo));
    
//     // Replace from/to info
//     html = html.replaceAll('{{FROM_NAME}}', businessInfo.name.isNotEmpty ? businessInfo.name : user.businessName);
//     html = html.replaceAll('{{FROM_ADDRESS}}', businessInfo.address);
//     html = html.replaceAll('{{FROM_CITY_STATE_ZIP}}', '${businessInfo.city}, ${businessInfo.state} ${businessInfo.zipCode}');
//     html = html.replaceAll('{{FROM_COUNTRY}}', businessInfo.country);
//     html = html.replaceAll('{{FROM_CONTACT}}', _formatContactInfo(businessInfo.phone, businessInfo.email));
    
//     html = html.replaceAll('{{TO_NAME}}', customer.name);
//     html = html.replaceAll('{{TO_ADDRESS}}', customer.address);
//     html = html.replaceAll('{{TO_CITY_STATE_ZIP}}', '${customer.city}, ${customer.state} ${customer.zipCode}');
//     html = html.replaceAll('{{TO_COUNTRY}}', customer.country);
//     html = html.replaceAll('{{TO_CONTACT}}', _formatContactInfo(customer.phone, customer.email));
    
//     // Replace dates
//     html = html.replaceAll('{{DATE_LABEL}}', document.type == 'Invoice' ? 'Invoice Date' : 'Date');
//     html = html.replaceAll('{{DOCUMENT_DATE}}', AppDateUtils.formatDate(document.date));
    
//     if (document.dueDate != null) {
//       final dueDateSection = '''
//       <div class="date-item">
//           <div class="date-label">Due Date</div>
//           <div class="date-value">${AppDateUtils.formatDate(document.dueDate!)}</div>
//       </div>
//       ''';
//       html = html.replaceAll('{{DUE_DATE_SECTION}}', dueDateSection);
//     } else {
//       html = html.replaceAll('{{DUE_DATE_SECTION}}', '');
//     }
    
//     // Replace items
//     html = html.replaceAll('{{ITEMS_ROWS}}', _generateItemsRows(document.items, document.currencySymbol));
    
//     // Replace amounts
//     html = html.replaceAll('{{SUBTOTAL}}', CurrencyUtils.formatAmount(document.subtotal, document.currencySymbol));
//     html = html.replaceAll('{{TAX_AMOUNT}}', CurrencyUtils.formatAmount(document.taxAmount, document.currencySymbol));
//     html = html.replaceAll('{{TOTAL_AMOUNT}}', CurrencyUtils.formatAmount(document.total, document.currencySymbol));
    
//     // Handle discount
//     if (document.discountAmount > 0) {
//       final discountRow = '''
//       <tr>
//           <td class="label">Discount</td>
//           <td class="amount">-${CurrencyUtils.formatAmount(document.discountAmount, document.currencySymbol)}</td>
//       </tr>
//       ''';
//       html = html.replaceAll('{{DISCOUNT_ROW}}', discountRow);
//     } else {
//       html = html.replaceAll('{{DISCOUNT_ROW}}', '');
//     }
    
//     // Replace notes and terms
//     html = html.replaceAll('{{NOTES_SECTION}}', _generateNotesSection(document.notes));
//     html = html.replaceAll('{{TERMS_SECTION}}', _generateTermsSection(document.terms));
    
//     // Replace footer
//     html = html.replaceAll('{{GENERATED_DATE}}', AppDateUtils.formatDateTime(DateTime.now()));
//     html = html.replaceAll('{{BUSINESS_FOOTER}}', _generateBusinessFooter(businessInfo));
    
//     return html;
//   }

//   static String _formatBusinessAddress(BusinessInfo info) {
//     final parts = <String>[];
//     if (info.address.isNotEmpty) parts.add(info.address);
//     if (info.city.isNotEmpty) {
//       String cityLine = info.city;
//       if (info.state.isNotEmpty) cityLine += ', ${info.state}';
//       if (info.zipCode.isNotEmpty) cityLine += ' ${info.zipCode}';
//       parts.add(cityLine);
//     }
//     if (info.country.isNotEmpty) parts.add(info.country);
//     return parts.join('<br>');
//   }

//   static String _formatBusinessContact(BusinessInfo info) {
//     final parts = <String>[];
//     if (info.phone.isNotEmpty) parts.add('Tel: ${info.phone}');
//     if (info.email.isNotEmpty) parts.add('Email: ${info.email}');
//     if (info.website.isNotEmpty) parts.add('Web: ${info.website}');
//     return parts.join('<br>');
//   }

//   static String _formatContactInfo(String phone, String email) {
//     final parts = <String>[];
//     if (phone.isNotEmpty) parts.add('<div>Phone: $phone</div>');
//     if (email.isNotEmpty) parts.add('<div>Email: $email</div>');
//     return parts.join('');
//   }

//   static String _generateItemsRows(List<DocumentItem> items, String currencySymbol) {
//     if (items.isEmpty) {
//       return '<tr><td colspan="4" style="text-align: center; padding: 20px; color: #6B7280;">No items found</td></tr>';
//     }
    
//     return items.map((item) {
//       final description = item.description.isNotEmpty 
//         ? '${item.name}<div class="item-description">${item.description}</div>'
//         : item.name;
      
//       return '''
//       <tr>
//           <td>$description</td>
//           <td class="text-center">${item.quantity} ${item.unit}</td>
//           <td class="text-right">${CurrencyUtils.formatAmount(item.unitPrice, currencySymbol)}</td>
//           <td class="text-right">${CurrencyUtils.formatAmount(item.total, currencySymbol)}</td>
//       </tr>
//       ''';
//     }).join('');
//   }

//   static String _generateNotesSection(String? notes) {
//     if (notes == null || notes.isEmpty) return '';
    
//     return '''
//     <div class="notes-section">
//         <div class="section-title">Notes</div>
//         <div class="notes-content">$notes</div>
//     </div>
//     ''';
//   }

//   static String _generateTermsSection(String? terms) {
//     if (terms == null || terms.isEmpty) return '';
    
//     return '''
//     <div class="notes-section">
//         <div class="section-title">Terms & Conditions</div>
//         <div class="notes-content">$terms</div>
//     </div>
//     ''';
//   }

//   static String _generateBusinessFooter(BusinessInfo info) {
//     final parts = <String>[];
//     if (info.taxId.isNotEmpty) parts.add('Tax ID: ${info.taxId}');
//     if (info.registrationNumber.isNotEmpty) parts.add('Reg. No: ${info.registrationNumber}');
    
//     return parts.isNotEmpty 
//       ? '<div style="margin-top: 10px;">${parts.join(' | ')}</div>'
//       : '';
//   }

//   /// Saves the PDF to device storage
//   static Future<String> savePDFToDevice({
//     required Uint8List pdfBytes,
//     required String fileName,
//   }) async {
//     try {
//       final directory = await getApplicationDocumentsDirectory();
//       final pdfDir = Directory('${directory.path}/pdfs');
      
//       // Create directory if it doesn't exist
//       if (!await pdfDir.exists()) {
//         await pdfDir.create(recursive: true);
//       }
      
//       final file = File('${pdfDir.path}/$fileName.html');
//       await file.writeAsBytes(pdfBytes);
//       return file.path;
//     } catch (e) {
//       throw Exception('Failed to save PDF: $e');
//     }
//   }

//   /// Shares the PDF document
//   static Future<void> shareDocument({
//     required Document document,
//     required Customer customer,
//     required User user,
//   }) async {
//     try {
//       final pdfBytes = await generateDocumentPDF(
//         document: document,
//         customer: customer,
//         user: user,
//       );
      
//       final fileName = '${document.type}_${document.number}_${customer.name.replaceAll(' ', '_')}';
//       final filePath = await savePDFToDevice(
//         pdfBytes: pdfBytes,
//         fileName: fileName,
//       );
      
//       await Share.shareXFiles(
//         [XFile(filePath)],
//         text: 'Please find attached ${document.type.toLowerCase()} ${document.number}',
//         subject: '${document.type} ${document.number} from ${user.businessName}',
//       );
      
//     } catch (e) {
//       throw Exception('Failed to share document: $e');
//     }
//   }

//   /// Prints the PDF document (placeholder implementation)
//   static Future<void> printDocument({
//     required Document document,
//     required Customer customer,
//     required User user,
//   }) async {
//     try {
//       // Generate the document content
//       final pdfBytes = await generateDocumentPDF(
//         document: document,
//         customer: customer,
//         user: user,
//       );
      
//       final fileName = '${document.type}_${document.number}_${customer.name.replaceAll(' ', '_')}';
//       final filePath = await savePDFToDevice(
//         pdfBytes: pdfBytes,
//         fileName: fileName,
//       );
      
//       // For now, we'll save the file and let the user handle printing
//       // In a real implementation, you would use the printing package
//       print('Document saved to: $filePath for printing');
      
//     } catch (e) {
//       throw Exception('Failed to print document: $e');
//     }
//   }

//   /// Generates a preview of the PDF as HTML (for web preview)
//   static Future<String> generatePreviewHTML({
//     required Document document,
//     required Customer customer,
//     required User user,
//   }) async {
//     return _generateHTMLContent(
//       document: document,
//       customer: customer,
//       user: user,
//     );
//   }

//   /// Open document in browser for preview
//   static Future<void> previewDocument({
//     required Document document,
//     required Customer customer,
//     required User user,
//   }) async {
//     try {
//       final html = await generatePreviewHTML(
//         document: document,
//         customer: customer,
//         user: user,
//       );
      
//       final fileName = 'preview_${document.type}_${document.number}';
//       final htmlBytes = Uint8List.fromList(html.codeUnits);
      
//       final filePath = await savePDFToDevice(
//         pdfBytes: htmlBytes,
//         fileName: fileName,
//       );
      
//       print('Preview saved to: $filePath');
//       // In a real implementation, you would open this file in a web view or browser
      
//     } catch (e) {
//       throw Exception('Failed to preview document: $e');
//     }
//   }
// }




//2




// lib/core/services/pdf_service.dart - COMPLETE IMPLEMENTATION WITH FLUTTER PDF
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:open_file/open_file.dart';
import '../utils/currency_utils.dart';
import '../utils/date_utils.dart';
import '../../data/models/document.dart';
import '../../data/models/customer.dart';
import '../../data/models/user.dart';

class PDFService {
  static const double _marginAll = 20.0;
  static const double _headerHeight = 80.0;

  /// Generate PDF document bytes
  static Future<Uint8List> generateDocumentPDF({
    required Document document,
    required Customer customer,
    required User user,
    PdfPageFormat pageFormat = PdfPageFormat.a4,
  }) async {
    final pdf = pw.Document();
    
    // Load fonts
    final ttf = await PdfGoogleFonts.interRegular();
    final ttfBold = await PdfGoogleFonts.interBold();
    final ttfMedium = await PdfGoogleFonts.interMedium();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.all(_marginAll),
        build: (pw.Context context) => [
          _buildHeader(document, user, ttfBold, ttfMedium),
          pw.SizedBox(height: 20),
          _buildBillToSection(customer, ttf, ttfBold),
          pw.SizedBox(height: 20),
          _buildDocumentInfo(document, ttf, ttfBold),
          pw.SizedBox(height: 20),
          _buildItemsTable(document.items, document.currencySymbol, ttf, ttfBold),
          pw.SizedBox(height: 20),
          _buildSummarySection(document, ttf, ttfBold),
          pw.SizedBox(height: 20),
          if (document.notes?.isNotEmpty == true) ...[
            _buildNotesSection(document.notes!, ttf, ttfBold),
            pw.SizedBox(height: 15),
          ],
          if (document.terms?.isNotEmpty == true) ...[
            _buildTermsSection(document.terms!, ttf, ttfBold),
            pw.SizedBox(height: 15),
          ],
          pw.Spacer(),
          _buildFooter(user, ttf),
        ],
      ),
    );

    return pdf.save();
  }

  /// Build PDF header with business info and logo
  static pw.Widget _buildHeader(Document document, User user, pw.Font boldFont, pw.Font mediumFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 20),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.blue, width: 2)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Business info section
          pw.Expanded(
            flex: 2,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  user.businessName,
                  style: pw.TextStyle(font: boldFont, fontSize: 24, color: PdfColors.blue),
                ),
                pw.SizedBox(height: 8),
                if (user.settings.businessInfo.address.isNotEmpty)
                  pw.Text(user.settings.businessInfo.address, style: pw.TextStyle(fontSize: 10)),
                if (user.settings.businessInfo.city.isNotEmpty)
                  pw.Text(
                    '${user.settings.businessInfo.city}${user.settings.businessInfo.state.isNotEmpty ? ', ${user.settings.businessInfo.state}' : ''} ${user.settings.businessInfo.zipCode}',
                    style: pw.TextStyle(fontSize: 10),
                  ),
                if (user.settings.businessInfo.country.isNotEmpty)
                  pw.Text(user.settings.businessInfo.country, style: pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 5),
                if (user.settings.businessInfo.phone.isNotEmpty)
                  pw.Text('Tel: ${user.settings.businessInfo.phone}', style: pw.TextStyle(fontSize: 10)),
                if (user.settings.businessInfo.email.isNotEmpty)
                  pw.Text('Email: ${user.settings.businessInfo.email}', style: pw.TextStyle(fontSize: 10)),
                if (user.settings.businessInfo.website.isNotEmpty)
                  pw.Text('Web: ${user.settings.businessInfo.website}', style: pw.TextStyle(fontSize: 10)),
              ],
            ),
          ),
          // Document type and info
          pw.Expanded(
            flex: 1,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  document.type.toUpperCase(),
                  style: pw.TextStyle(font: boldFont, fontSize: 28, color: PdfColors.blue),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  document.formattedNumber,
                  style: pw.TextStyle(font: mediumFont, fontSize: 16, color: PdfColors.grey700),
                ),
                pw.SizedBox(height: 10),
                _buildStatusBadge(document.status, mediumFont),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build status badge
  static pw.Widget _buildStatusBadge(String status, pw.Font font) {
    PdfColor backgroundColor;
    PdfColor textColor = PdfColors.white;

    switch (status.toLowerCase()) {
      case 'paid':
        backgroundColor = PdfColors.green;
        break;
      case 'sent':
        backgroundColor = PdfColors.orange;
        break;
      case 'draft':
        backgroundColor = PdfColors.grey;
        break;
      case 'overdue':
        backgroundColor = PdfColors.red;
        break;
      default:
        backgroundColor = PdfColors.blue;
    }

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: pw.BoxDecoration(
        color: backgroundColor,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Text(
        status.toUpperCase(),
        style: pw.TextStyle(
          font: font,
          fontSize: 10,
          color: textColor,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  /// Build bill-to section
  static pw.Widget _buildBillToSection(Customer customer, pw.Font font, pw.Font boldFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'BILL TO:',
          style: pw.TextStyle(font: boldFont, fontSize: 12, color: PdfColors.blue),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          customer.displayName,
          style: pw.TextStyle(font: boldFont, fontSize: 14),
        ),
        if (customer.contactPerson?.isNotEmpty == true && customer.contactPerson != customer.name)
          pw.Text('Attn: ${customer.contactPerson}', style: pw.TextStyle(font: font, fontSize: 11)),
        if (customer.address.isNotEmpty)
          pw.Text(customer.address, style: pw.TextStyle(font: font, fontSize: 11)),
        if (customer.city.isNotEmpty)
          pw.Text(
            '${customer.city}${customer.state.isNotEmpty ? ', ${customer.state}' : ''} ${customer.zipCode}',
            style: pw.TextStyle(font: font, fontSize: 11),
          ),
        if (customer.country.isNotEmpty)
          pw.Text(customer.country, style: pw.TextStyle(font: font, fontSize: 11)),
        pw.SizedBox(height: 5),
        if (customer.email.isNotEmpty)
          pw.Text('Email: ${customer.email}', style: pw.TextStyle(font: font, fontSize: 11)),
        if (customer.phone.isNotEmpty)
          pw.Text('Phone: ${customer.phone}', style: pw.TextStyle(font: font, fontSize: 11)),
      ],
    );
  }

  /// Build document information section
  static pw.Widget _buildDocumentInfo(Document document, pw.Font font, pw.Font boldFont) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Date:', AppDateUtils.formatDate(document.date), font, boldFont),
            if (document.dueDate != null)
              _buildInfoRow('Due Date:', AppDateUtils.formatDate(document.dueDate!), font, boldFont),
            _buildInfoRow('Currency:', '${document.currency} (${document.currencySymbol})', font, boldFont),
          ],
        ),
        if (document.paymentStatus != PaymentStatus.pending) ...[
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              _buildInfoRow('Payment Status:', document.paymentStatus.displayName, font, boldFont),
              if (document.paidAmount > 0)
                _buildInfoRow('Paid Amount:', CurrencyUtils.formatAmount(document.paidAmount, document.currencySymbol), font, boldFont),
              if (document.remainingAmount > 0)
                _buildInfoRow('Remaining:', CurrencyUtils.formatAmount(document.remainingAmount, document.currencySymbol), font, boldFont),
            ],
          ),
        ],
      ],
    );
  }

  /// Build info row helper
  static pw.Widget _buildInfoRow(String label, String value, pw.Font font, pw.Font boldFont) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(font: font, fontSize: 11, color: PdfColors.grey700),
          ),
          pw.SizedBox(width: 8),
          pw.Text(
            value,
            style: pw.TextStyle(font: boldFont, fontSize: 11),
          ),
        ],
      ),
    );
  }

  /// Build items table
  static pw.Widget _buildItemsTable(List<DocumentItem> items, String currencySymbol, pw.Font font, pw.Font boldFont) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: {
        0: const pw.FlexColumnWidth(3),
        1: const pw.FlexColumnWidth(1),
        2: const pw.FlexColumnWidth(1.2),
        3: const pw.FlexColumnWidth(1.2),
      },
      children: [
        // Header row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey100),
          children: [
            _buildTableHeader('Description', boldFont),
            _buildTableHeader('Qty', boldFont),
            _buildTableHeader('Unit Price', boldFont),
            _buildTableHeader('Total', boldFont),
          ],
        ),
        // Item rows
        ...items.map((item) => pw.TableRow(
          children: [
            _buildTableCell(_buildItemDescription(item, font), font),
            _buildTableCell('${item.quantity.toStringAsFixed(item.quantity.truncateToDouble() == item.quantity ? 0 : 2)} ${item.unit}', font, alignment: pw.Alignment.center),
            _buildTableCell(CurrencyUtils.formatAmount(item.unitPrice, currencySymbol), font, alignment: pw.Alignment.centerRight),
            _buildTableCell(CurrencyUtils.formatAmount(item.total, currencySymbol), boldFont, alignment: pw.Alignment.centerRight),
          ],
        )).toList(),
      ],
    );
  }

  /// Build table header
  static pw.Widget _buildTableHeader(String text, pw.Font boldFont) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: boldFont, fontSize: 11, color: PdfColors.blue),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  /// Build table cell
  static pw.Widget _buildTableCell(dynamic content, pw.Font font, {pw.Alignment alignment = pw.Alignment.centerLeft}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      alignment: alignment,
      child: content is pw.Widget
          ? content
          : pw.Text(
              content.toString(),
              style: pw.TextStyle(font: font, fontSize: 10),
            ),
    );
  }

  /// Build item description with optional details
  static pw.Widget _buildItemDescription(DocumentItem item, pw.Font font) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          item.name,
          style: pw.TextStyle(font: font, fontSize: 10, fontWeight: pw.FontWeight.bold),
        ),
        if (item.description.isNotEmpty) ...[
          pw.SizedBox(height: 2),
          pw.Text(
            item.description,
            style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey600),
          ),
        ],
      ],
    );
  }

  /// Build summary section with totals
  static pw.Widget _buildSummarySection(Document document, pw.Font font, pw.Font boldFont) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Container(
          width: 250,
          child: pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(2),
              1: const pw.FlexColumnWidth(1),
            },
            children: [
              _buildSummaryRow('Subtotal', CurrencyUtils.formatAmount(document.subtotal, document.currencySymbol), font),
              if (document.discountAmount > 0)
                _buildSummaryRow('Discount', '-${CurrencyUtils.formatAmount(document.discountAmount, document.currencySymbol)}', font),
              if (document.taxAmount > 0)
                _buildSummaryRow('Tax', CurrencyUtils.formatAmount(document.taxAmount, document.currencySymbol), font),
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                children: [
                  _buildSummaryCell('TOTAL', boldFont, color: PdfColors.blue),
                  _buildSummaryCell(CurrencyUtils.formatAmount(document.total, document.currencySymbol), boldFont, color: PdfColors.blue, alignment: pw.Alignment.centerRight),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build summary row
  static pw.TableRow _buildSummaryRow(String label, String amount, pw.Font font) {
    return pw.TableRow(
      children: [
        _buildSummaryCell(label, font),
        _buildSummaryCell(amount, font, alignment: pw.Alignment.centerRight),
      ],
    );
  }

  /// Build summary cell
  static pw.Widget _buildSummaryCell(String text, pw.Font font, {PdfColor color = PdfColors.black, pw.Alignment alignment = pw.Alignment.centerLeft}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      alignment: alignment,
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, fontSize: 11, color: color),
      ),
    );
  }

  /// Build notes section
  static pw.Widget _buildNotesSection(String notes, pw.Font font, pw.Font boldFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'NOTES',
          style: pw.TextStyle(font: boldFont, fontSize: 12, color: PdfColors.blue),
        ),
        pw.SizedBox(height: 8),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey50,
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            notes,
            style: pw.TextStyle(font: font, fontSize: 10),
          ),
        ),
      ],
    );
  }

  /// Build terms section
  static pw.Widget _buildTermsSection(String terms, pw.Font font, pw.Font boldFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'TERMS & CONDITIONS',
          style: pw.TextStyle(font: boldFont, fontSize: 12, color: PdfColors.blue),
        ),
        pw.SizedBox(height: 8),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey50,
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            terms,
            style: pw.TextStyle(font: font, fontSize: 10),
          ),
        ),
      ],
    );
  }

  /// Build footer
  static pw.Widget _buildFooter(User user, pw.Font font) {
    final businessInfo = user.settings.businessInfo;
    final footerParts = <String>[];
    
    if (businessInfo.taxId.isNotEmpty) footerParts.add('Tax ID: ${businessInfo.taxId}');
    if (businessInfo.registrationNumber.isNotEmpty) footerParts.add('Reg. No: ${businessInfo.registrationNumber}');
    
    return pw.Column(
      children: [
        pw.Divider(color: PdfColors.grey300),
        pw.SizedBox(height: 8),
        pw.Text(
          'Generated on ${AppDateUtils.formatDateTime(DateTime.now())}',
          style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey600),
          textAlign: pw.TextAlign.center,
        ),
        if (footerParts.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(
            footerParts.join(' | '),
            style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey600),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ],
    );
  }

  /// Save PDF to device storage
  static Future<String> savePDFToDevice({
    required Uint8List pdfBytes,
    required String fileName,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final pdfDir = Directory('${directory.path}/quotely_pdfs');
      
      // Create directory if it doesn't exist
      if (!await pdfDir.exists()) {
        await pdfDir.create(recursive: true);
      }
      
      final file = File('${pdfDir.path}/$fileName.pdf');
      await file.writeAsBytes(pdfBytes);
      return file.path;
    } catch (e) {
      throw Exception('Failed to save PDF: $e');
    }
  }

  /// Share PDF document
  static Future<void> shareDocument({
    required Document document,
    required Customer customer,
    required User user,
  }) async {
    try {
      final pdfBytes = await generateDocumentPDF(
        document: document,
        customer: customer,
        user: user,
      );
      
      final fileName = '${document.type}_${document.formattedNumber}_${customer.name.replaceAll(' ', '_')}';
      final filePath = await savePDFToDevice(
        pdfBytes: pdfBytes,
        fileName: fileName,
      );
      
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Please find attached ${document.type.toLowerCase()} ${document.formattedNumber}',
        subject: '${document.type} ${document.formattedNumber} from ${user.businessName}',
      );
      
    } catch (e) {
      throw Exception('Failed to share document: $e');
    }
  }

  /// Print PDF document
  static Future<void> printDocument({
    required Document document,
    required Customer customer,
    required User user,
  }) async {
    try {
      final pdfBytes = await generateDocumentPDF(
        document: document,
        customer: customer,
        user: user,
      );
      
      await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdfBytes);
      
    } catch (e) {
      throw Exception('Failed to print document: $e');
    }
  }

  /// Preview PDF document
  static Future<void> previewDocument({
    required Document document,
    required Customer customer,
    required User user,
  }) async {
    try {
      final pdfBytes = await generateDocumentPDF(
        document: document,
        customer: customer,
        user: user,
      );
      
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
        name: '${document.type} ${document.formattedNumber}',
      );
      
    } catch (e) {
      throw Exception('Failed to preview document: $e');
    }
  }

  /// Open saved PDF file
  static Future<void> openPDF(String filePath) async {
    try {
      final result = await OpenFile.open(filePath);
      if (result.type != ResultType.done) {
        throw Exception('Could not open PDF: ${result.message}');
      }
    } catch (e) {
      throw Exception('Failed to open PDF: $e');
    }
  }

  /// Get list of saved PDFs
  static Future<List<File>> getSavedPDFs() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final pdfDir = Directory('${directory.path}/quotely_pdfs');
      
      if (!await pdfDir.exists()) {
        return [];
      }
      
      final files = pdfDir.listSync()
          .whereType<File>()
          .where((file) => file.path.toLowerCase().endsWith('.pdf'))
          .toList();
      
      // Sort by modification date (newest first)
      files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      
      return files;
    } catch (e) {
      return [];
    }
  }

  /// Delete PDF file
  static Future<bool> deletePDF(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}