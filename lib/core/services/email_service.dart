// lib/core/services/email_service.dart - EMAIL SENDING SERVICE
import 'dart:io';
import 'dart:typed_data';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/document.dart';
import '../../data/models/customer.dart';
import '../../data/models/user.dart';
import 'pdf_service.dart';

class EmailService {
  /// Email configuration model
  static EmailConfig? _config;
  
  /// Initialize email service with SMTP configuration
  static void initialize(EmailConfig config) {
    _config = config;
  }
  
  /// Send document via email with PDF attachment
  static Future<EmailResult> sendDocumentByEmail({
    required Document document,
    required Customer customer,
    required User user,
    String? customMessage,
    List<String>? ccRecipients,
    List<String>? bccRecipients,
  }) async {
    try {
      if (_config == null) {
        // If no SMTP config, use native email client
        return await _sendViaSystemEmail(
          document: document,
          customer: customer,
          user: user,
          customMessage: customMessage,
        );
      }
      
      // Generate PDF attachment
      final pdfBytes = await PDFService.generateDocumentPDF(
        document: document,
        customer: customer,
        user: user,
      );
      
      // Create SMTP server configuration
      final smtpServer = _buildSmtpServer();
      
      // Create email message
      final message = Message()
        ..from = Address(_config!.fromEmail, user.businessName)
        ..recipients.add(customer.email)
        ..subject = _buildEmailSubject(document, user)
        ..html = _buildEmailBody(document, customer, user, customMessage);
      
      // Add CC recipients
      if (ccRecipients != null && ccRecipients.isNotEmpty) {
        message.ccRecipients.addAll(ccRecipients.map((email) => Address(email)));
      }
      
      // Add BCC recipients
      if (bccRecipients != null && bccRecipients.isNotEmpty) {
        message.bccRecipients.addAll(bccRecipients.map((email) => Address(email)));
      }
      
      // Attach PDF
      final fileName = '${document.type}_${document.formattedNumber}_${customer.name.replaceAll(' ', '_')}.pdf';
      message.attachments.add(FileAttachment(
        file: File.fromRawPath(pdfBytes),
        fileName: fileName,
        contentType: 'application/pdf',
      ));
      
      // Send email
      final sendReport = await send(message, smtpServer);
      
      return EmailResult(
        success: true,
        messageId: sendReport.toString(),
        sentAt: DateTime.now(),
      );
      
    } catch (e) {
      return EmailResult(
        success: false,
        error: 'Failed to send email: $e',
      );
    }
  }
  
  /// Send email using system default email client
  static Future<EmailResult> _sendViaSystemEmail({
    required Document document,
    required Customer customer,
    required User user,
    String? customMessage,
  }) async {
    try {
      // Generate PDF and save it
      final pdfBytes = await PDFService.generateDocumentPDF(
        document: document,
        customer: customer,
        user: user,
      );
      
      final fileName = '${document.type}_${document.formattedNumber}_${customer.name.replaceAll(' ', '_')}';
      final filePath = await PDFService.savePDFToDevice(
        pdfBytes: pdfBytes,
        fileName: fileName,
      );
      
      // Build email URI
      final subject = Uri.encodeComponent(_buildEmailSubject(document, user));
      final body = Uri.encodeComponent(_buildPlainTextEmailBody(document, customer, user, customMessage));
      final recipient = Uri.encodeComponent(customer.email);
      
      final emailUri = 'mailto:$recipient?subject=$subject&body=$body';
      
      if (await canLaunchUrl(Uri.parse(emailUri))) {
        await launchUrl(Uri.parse(emailUri));
        
        return EmailResult(
          success: true,
          message: 'Email client opened. PDF saved at: $filePath',
          sentAt: DateTime.now(),
          attachmentPath: filePath,
        );
      } else {
        return EmailResult(
          success: false,
          error: 'Could not open email client',
          attachmentPath: filePath,
        );
      }
      
    } catch (e) {
      return EmailResult(
        success: false,
        error: 'Failed to prepare email: $e',
      );
    }
  }
  
  /// Build SMTP server configuration
  static SmtpServer _buildSmtpServer() {
    if (_config == null) {
      throw Exception('Email configuration not initialized');
    }
    
    switch (_config!.provider.toLowerCase()) {
      case 'gmail':
        return gmail(_config!.fromEmail, _config!.password);
      case 'outlook':
      case 'hotmail':
        return hotmail(_config!.fromEmail, _config!.password);
      case 'yahoo':
        return yahoo(_config!.fromEmail, _config!.password);
      default:
        return SmtpServer(
          _config!.smtpServer,
          port: _config!.port,
          ssl: _config!.useSSL,
          username: _config!.fromEmail,
          password: _config!.password,
        );
    }
  }
  
  /// Build email subject
  static String _buildEmailSubject(Document document, User user) {
    return '${document.type} ${document.formattedNumber} from ${user.businessName}';
  }
  
  /// Build HTML email body
  static String _buildEmailBody(Document document, Customer customer, User user, String? customMessage) {
    final customerName = customer.contactPerson?.isNotEmpty == true 
        ? customer.contactPerson!
        : customer.displayName;
    
    return '''
<!DOCTYPE html>
<html>
<head>
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: #f8f9fa; padding: 20px; border-radius: 8px; margin-bottom: 20px; }
        .content { margin-bottom: 20px; }
        .document-info { background: #e3f2fd; padding: 15px; border-radius: 8px; margin: 20px 0; }
        .footer { border-top: 1px solid #eee; padding-top: 20px; margin-top: 30px; font-size: 12px; color: #666; }
        .business-info { margin-top: 10px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h2 style="margin: 0; color: #1976d2;">${user.businessName}</h2>
        </div>
        
        <div class="content">
            <p>Dear $customerName,</p>
            
            ${customMessage?.isNotEmpty == true ? '<p>$customMessage</p>' : ''}
            
            <p>Please find attached your ${document.type.toLowerCase()} for your review.</p>
            
            <div class="document-info">
                <strong>${document.type}: ${document.formattedNumber}</strong><br>
                <strong>Date:</strong> ${_formatDate(document.date)}<br>
                ${document.dueDate != null ? '<strong>Due Date:</strong> ${_formatDate(document.dueDate!)}<br>' : ''}
                <strong>Amount:</strong> ${document.currencySymbol}${document.total.toStringAsFixed(2)}<br>
                <strong>Status:</strong> ${document.status}
            </div>
            
            ${_buildPaymentInstructions(document, user)}
            
            <p>If you have any questions or need assistance, please don't hesitate to contact us.</p>
            
            <p>Thank you for your business!</p>
        </div>
        
        <div class="footer">
            <div class="business-info">
                <strong>${user.businessName}</strong><br>
                ${user.settings.businessInfo.address.isNotEmpty ? '${user.settings.businessInfo.address}<br>' : ''}
                ${user.settings.businessInfo.city.isNotEmpty ? '${user.settings.businessInfo.city}${user.settings.businessInfo.state.isNotEmpty ? ', ${user.settings.businessInfo.state}' : ''} ${user.settings.businessInfo.zipCode}<br>' : ''}
                ${user.settings.businessInfo.country.isNotEmpty ? '${user.settings.businessInfo.country}<br>' : ''}
                ${user.settings.businessInfo.phone.isNotEmpty ? 'Phone: ${user.settings.businessInfo.phone}<br>' : ''}
                ${user.settings.businessInfo.email.isNotEmpty ? 'Email: ${user.settings.businessInfo.email}<br>' : ''}
                ${user.settings.businessInfo.website.isNotEmpty ? 'Website: ${user.settings.businessInfo.website}' : ''}
            </div>
        </div>
    </div>
</body>
</html>
    ''';
  }
  
  /// Build plain text email body for system email
  static String _buildPlainTextEmailBody(Document document, Customer customer, User user, String? customMessage) {
    final customerName = customer.contactPerson?.isNotEmpty == true 
        ? customer.contactPerson!
        : customer.displayName;
    
    final buffer = StringBuffer();
    buffer.writeln('Dear $customerName,');
    buffer.writeln();
    
    if (customMessage?.isNotEmpty == true) {
      buffer.writeln(customMessage);
      buffer.writeln();
    }
    
    buffer.writeln('Please find attached your ${document.type.toLowerCase()} for your review.');
    buffer.writeln();
    buffer.writeln('${document.type}: ${document.formattedNumber}');
    buffer.writeln('Date: ${_formatDate(document.date)}');
    if (document.dueDate != null) {
      buffer.writeln('Due Date: ${_formatDate(document.dueDate!)}');
    }
    buffer.writeln('Amount: ${document.currencySymbol}${document.total.toStringAsFixed(2)}');
    buffer.writeln('Status: ${document.status}');
    buffer.writeln();
    
    if (document.type.toLowerCase() == 'invoice' && document.paymentStatus != PaymentStatus.paid) {
      buffer.writeln('Payment Instructions:');
      buffer.writeln('Please remit payment within the specified terms.');
      if (user.settings.businessInfo.email.isNotEmpty) {
        buffer.writeln('For payment inquiries, contact: ${user.settings.businessInfo.email}');
      }
      buffer.writeln();
    }
    
    buffer.writeln('If you have any questions or need assistance, please don\'t hesitate to contact us.');
    buffer.writeln();
    buffer.writeln('Thank you for your business!');
    buffer.writeln();
    buffer.writeln('Best regards,');
    buffer.writeln(user.businessName);
    
    return buffer.toString();
  }
  
  /// Build payment instructions section
  static String _buildPaymentInstructions(Document document, User user) {
    if (document.type.toLowerCase() != 'invoice' || document.paymentStatus == PaymentStatus.paid) {
      return '';
    }
    
    return '''
            <div style="background: #fff3cd; border: 1px solid #ffeaa7; padding: 15px; border-radius: 8px; margin: 20px 0;">
                <h4 style="margin: 0 0 10px 0; color: #856404;">Payment Instructions</h4>
                <p style="margin: 0;">Please remit payment within the specified terms.</p>
                ${user.settings.businessInfo.email.isNotEmpty ? '<p style="margin: 5px 0 0 0;"><strong>Payment inquiries:</strong> ${user.settings.businessInfo.email}</p>' : ''}
            </div>
    ''';
  }
  
  /// Format date helper
  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
  
  /// Send payment reminder email
  static Future<EmailResult> sendPaymentReminder({
    required Document document,
    required Customer customer,
    required User user,
    required ReminderType reminderType,
    String? customMessage,
  }) async {
    try {
      final subject = _buildReminderSubject(document, reminderType);
      final body = _buildReminderBody(document, customer, user, reminderType, customMessage);
      
      if (_config != null) {
        final smtpServer = _buildSmtpServer();
        final message = Message()
          ..from = Address(_config!.fromEmail, user.businessName)
          ..recipients.add(customer.email)
          ..subject = subject
          ..html = body;
        
        final sendReport = await send(message, smtpServer);
        
        return EmailResult(
          success: true,
          messageId: sendReport.toString(),
          sentAt: DateTime.now(),
        );
      } else {
        // Use system email
        final encodedSubject = Uri.encodeComponent(subject);
        final plainBody = _buildReminderPlainBody(document, customer, user, reminderType, customMessage);
        final encodedBody = Uri.encodeComponent(plainBody);
        final recipient = Uri.encodeComponent(customer.email);
        
        final emailUri = 'mailto:$recipient?subject=$encodedSubject&body=$encodedBody';
        
        if (await canLaunchUrl(Uri.parse(emailUri))) {
          await launchUrl(Uri.parse(emailUri));
          return EmailResult(success: true, sentAt: DateTime.now());
        } else {
          return EmailResult(success: false, error: 'Could not open email client');
        }
      }
    } catch (e) {
      return EmailResult(success: false, error: 'Failed to send reminder: $e');
    }
  }
  
  /// Build reminder email subject
  static String _buildReminderSubject(Document document, ReminderType reminderType) {
    switch (reminderType) {
      case ReminderType.gentle:
        return 'Payment Reminder: ${document.type} ${document.formattedNumber}';
      case ReminderType.urgent:
        return 'Urgent: Payment Overdue - ${document.type} ${document.formattedNumber}';
      case ReminderType.final:
        return 'Final Notice: Payment Required - ${document.type} ${document.formattedNumber}';
    }
  }
  
  /// Build reminder email body
  static String _buildReminderBody(Document document, Customer customer, User user, ReminderType reminderType, String? customMessage) {
    final customerName = customer.contactPerson?.isNotEmpty == true 
        ? customer.contactPerson!
        : customer.displayName;
    
    final urgencyColor = reminderType == ReminderType.final ? '#dc3545' : 
                        reminderType == ReminderType.urgent ? '#fd7e14' : '#28a745';
    
    final daysOverdue = document.dueDate != null 
        ? DateTime.now().difference(document.dueDate!).inDays 
        : 0;
    
    return '''
<!DOCTYPE html>
<html>
<head>
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: #f8f9fa; padding: 20px; border-radius: 8px; margin-bottom: 20px; }
        .alert { padding: 15px; border-radius: 8px; margin: 20px 0; }
        .alert-${reminderType.name} { background: ${urgencyColor}15; border: 1px solid $urgencyColor; color: ${urgencyColor}; }
        .document-info { background: #e3f2fd; padding: 15px; border-radius: 8px; margin: 20px 0; }
        .footer { border-top: 1px solid #eee; padding-top: 20px; margin-top: 30px; font-size: 12px; color: #666; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h2 style="margin: 0; color: #1976d2;">${user.businessName}</h2>
        </div>
        
        <div class="alert alert-${reminderType.name}">
            <strong>${_getReminderTitle(reminderType)}</strong>
            ${daysOverdue > 0 ? '<br>This invoice is $daysOverdue days overdue.' : ''}
        </div>
        
        <p>Dear $customerName,</p>
        
        ${customMessage?.isNotEmpty == true ? '<p>$customMessage</p>' : ''}
        
        <p>${_getReminderMessage(reminderType)}</p>
        
        <div class="document-info">
            <strong>${document.type}: ${document.formattedNumber}</strong><br>
            <strong>Original Date:</strong> ${_formatDate(document.date)}<br>
            <strong>Due Date:</strong> ${_formatDate(document.dueDate!)}<br>
            <strong>Amount Due:</strong> ${document.currencySymbol}${document.remainingAmount.toStringAsFixed(2)}<br>
            ${document.paidAmount > 0 ? '<strong>Amount Paid:</strong> ${document.currencySymbol}${document.paidAmount.toStringAsFixed(2)}<br>' : ''}
        </div>
        
        <p>Please remit payment as soon as possible to avoid any service interruptions.</p>
        
        <p>If you have already sent payment, please disregard this notice. If you have any questions about this invoice, please contact us immediately.</p>
        
        <p>Thank you for your prompt attention to this matter.</p>
        
        <div class="footer">
            <strong>${user.businessName}</strong><br>
            ${user.settings.businessInfo.phone.isNotEmpty ? 'Phone: ${user.settings.businessInfo.phone}<br>' : ''}
            ${user.settings.businessInfo.email.isNotEmpty ? 'Email: ${user.settings.businessInfo.email}' : ''}
        </div>
    </div>
</body>
</html>
    ''';
  }
  
  /// Build plain text reminder body
  static String _buildReminderPlainBody(Document document, Customer customer, User user, ReminderType reminderType, String? customMessage) {
    final customerName = customer.contactPerson?.isNotEmpty == true 
        ? customer.contactPerson!
        : customer.displayName;
    
    final daysOverdue = document.dueDate != null 
        ? DateTime.now().difference(document.dueDate!).inDays 
        : 0;
    
    final buffer = StringBuffer();
    buffer.writeln('*** ${_getReminderTitle(reminderType)} ***');
    if (daysOverdue > 0) {
      buffer.writeln('This invoice is $daysOverdue days overdue.');
    }
    buffer.writeln();
    buffer.writeln('Dear $customerName,');
    buffer.writeln();
    
    if (customMessage?.isNotEmpty == true) {
      buffer.writeln(customMessage);
      buffer.writeln();
    }
    
    buffer.writeln(_getReminderMessage(reminderType));
    buffer.writeln();
    buffer.writeln('${document.type}: ${document.formattedNumber}');
    buffer.writeln('Original Date: ${_formatDate(document.date)}');
    buffer.writeln('Due Date: ${_formatDate(document.dueDate!)}');
    buffer.writeln('Amount Due: ${document.currencySymbol}${document.remainingAmount.toStringAsFixed(2)}');
    if (document.paidAmount > 0) {
      buffer.writeln('Amount Paid: ${document.currencySymbol}${document.paidAmount.toStringAsFixed(2)}');
    }
    buffer.writeln();
    buffer.writeln('Please remit payment as soon as possible to avoid any service interruptions.');
    buffer.writeln();
    buffer.writeln('If you have already sent payment, please disregard this notice. If you have any questions about this invoice, please contact us immediately.');
    buffer.writeln();
    buffer.writeln('Thank you for your prompt attention to this matter.');
    buffer.writeln();
    buffer.writeln('Best regards,');
    buffer.writeln(user.businessName);
    
    return buffer.toString();
  }
  
  /// Get reminder title based on type
  static String _getReminderTitle(ReminderType reminderType) {
    switch (reminderType) {
      case ReminderType.gentle:
        return 'Payment Reminder';
      case ReminderType.urgent:
        return 'Urgent Payment Required';
      case ReminderType.final:
        return 'Final Payment Notice';
    }
  }
  
  /// Get reminder message based on type
  static String _getReminderMessage(ReminderType reminderType) {
    switch (reminderType) {
      case ReminderType.gentle:
        return 'This is a friendly reminder that payment for the following invoice is now due.';
      case ReminderType.urgent:
        return 'This invoice is now overdue. Please arrange for immediate payment to avoid any service interruptions.';
      case ReminderType.final:
        return 'This is our final notice regarding the overdue payment below. Immediate payment is required to maintain our business relationship.';
    }
  }
  
  /// Test email configuration
  static Future<bool> testEmailConfiguration(EmailConfig config) async {
    try {
      final smtpServer = _buildSmtpServerFromConfig(config);
      
      final testMessage = Message()
        ..from = Address(config.fromEmail, 'Test')
        ..recipients.add(config.fromEmail)
        ..subject = 'Quotely Email Configuration Test'
        ..text = 'This is a test email to verify your email configuration is working properly.';
      
      await send(testMessage, smtpServer);
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Build SMTP server from config (for testing)
  static SmtpServer _buildSmtpServerFromConfig(EmailConfig config) {
    switch (config.provider.toLowerCase()) {
      case 'gmail':
        return gmail(config.fromEmail, config.password);
      case 'outlook':
      case 'hotmail':
        return hotmail(config.fromEmail, config.password);
      case 'yahoo':
        return yahoo(config.fromEmail, config.password);
      default:
        return SmtpServer(
          config.smtpServer,
          port: config.port,
          ssl: config.useSSL,
          username: config.fromEmail,
          password: config.password,
        );
    }
  }
}

/// Email configuration model
class EmailConfig {
  final String provider;
  final String smtpServer;
  final int port;
  final bool useSSL;
  final String fromEmail;
  final String password;
  final String? displayName;

  EmailConfig({
    required this.provider,
    required this.smtpServer,
    required this.port,
    required this.useSSL,
    required this.fromEmail,
    required this.password,
    this.displayName,
  });

  factory EmailConfig.fromJson(Map<String, dynamic> json) {
    return EmailConfig(
      provider: json['provider'] ?? '',
      smtpServer: json['smtp_server'] ?? '',
      port: json['port'] ?? 587,
      useSSL: json['use_ssl'] ?? true,
      fromEmail: json['from_email'] ?? '',
      password: json['password'] ?? '',
      displayName: json['display_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'provider': provider,
      'smtp_server': smtpServer,
      'port': port,
      'use_ssl': useSSL,
      'from_email': fromEmail,
      'password': password,
      'display_name': displayName,
    };
  }
}

/// Email sending result
class EmailResult {
  final bool success;
  final String? messageId;
  final String? error;
  final String? message;
  final DateTime? sentAt;
  final String? attachmentPath;

  EmailResult({
    required this.success,
    this.messageId,
    this.error,
    this.message,
    this.sentAt,
    this.attachmentPath,
  });
}

/// Reminder types
enum ReminderType {
  gentle,
  urgent,
  final;
}