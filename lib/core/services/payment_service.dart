// lib/core/services/payment_service.dart - PAYMENT TRACKING SERVICE
import 'dart:convert';
import '../../data/models/document.dart';
import '../../data/models/customer.dart';
import '../utils/currency_utils.dart';
import 'storage_service.dart';

class PaymentService {
  /// Add payment to a document
  static Future<PaymentResult> addPayment({
    required String documentId,
    required double amount,
    required DateTime paymentDate,
    required String paymentMethod,
    String? reference,
    String? notes,
  }) async {
    try {
      // Get current document
      final document = await StorageService.getDocument(documentId);
      if (document == null) {
        return PaymentResult(
          success: false,
          error: 'Document not found',
        );
      }

      // Validate payment amount
      if (amount <= 0) {
        return PaymentResult(
          success: false,
          error: 'Payment amount must be greater than zero',
        );
      }

      if (amount > document.remainingAmount) {
        return PaymentResult(
          success: false,
          error: 'Payment amount cannot exceed remaining balance',
        );
      }

      // Create new payment record
      final paymentRecord = PaymentRecord(
        id: _generateId(),
        documentId: documentId,
        amount: amount,
        date: paymentDate,
        method: paymentMethod,
        reference: reference,
        notes: notes,
        createdAt: DateTime.now(),
      );

      // Calculate new payment totals
      final newPaidAmount = document.paidAmount + amount;
      final newRemainingAmount = document.total - newPaidAmount;
      
      // Determine new payment status
      PaymentStatus newPaymentStatus;
      if (newRemainingAmount <= 0) {
        newPaymentStatus = PaymentStatus.paid;
      } else if (newPaidAmount > 0) {
        newPaymentStatus = PaymentStatus.partiallyPaid;
      } else {
        newPaymentStatus = PaymentStatus.pending;
      }

      // Update document with new payment information
      final updatedPayments = [...document.payments, paymentRecord];
      final updatedDocument = document.copyWith(
        paidAmount: newPaidAmount,
        remainingAmount: newRemainingAmount,
        payments: updatedPayments,
        paymentStatus: newPaymentStatus,
        lastPaymentDate: paymentDate,
        updatedAt: DateTime.now(),
      );

      // Save updated document
      await StorageService.saveDocument(updatedDocument);

      return PaymentResult(
        success: true,
        paymentRecord: paymentRecord,
        updatedDocument: updatedDocument,
        message: 'Payment added successfully',
      );

    } catch (e) {
      return PaymentResult(
        success: false,
        error: 'Failed to add payment: $e',
      );
    }
  }

  /// Remove payment from a document
  static Future<PaymentResult> removePayment({
    required String documentId,
    required String paymentId,
  }) async {
    try {
      // Get current document
      final document = await StorageService.getDocument(documentId);
      if (document == null) {
        return PaymentResult(
          success: false,
          error: 'Document not found',
        );
      }

      // Find the payment to remove
      final paymentToRemove = document.payments.firstWhere(
        (p) => p.id == paymentId,
        orElse: () => throw Exception('Payment not found'),
      );

      // Remove the payment from the list
      final updatedPayments = document.payments.where((p) => p.id != paymentId).toList();

      // Recalculate payment totals
      final newPaidAmount = document.paidAmount - paymentToRemove.amount;
      final newRemainingAmount = document.total - newPaidAmount;

      // Determine new payment status
      PaymentStatus newPaymentStatus;
      if (newRemainingAmount <= 0) {
        newPaymentStatus = PaymentStatus.paid;
      } else if (newPaidAmount > 0) {
        newPaymentStatus = PaymentStatus.partiallyPaid;
      } else {
        newPaymentStatus = PaymentStatus.pending;
      }

      // Find new last payment date
      DateTime? newLastPaymentDate;
      if (updatedPayments.isNotEmpty) {
        newLastPaymentDate = updatedPayments
            .map((p) => p.date)
            .reduce((a, b) => a.isAfter(b) ? a : b);
      }

      // Update document
      final updatedDocument = document.copyWith(
        paidAmount: newPaidAmount,
        remainingAmount: newRemainingAmount,
        payments: updatedPayments,
        paymentStatus: newPaymentStatus,
        lastPaymentDate: newLastPaymentDate,
        updatedAt: DateTime.now(),
      );

      // Save updated document
      await StorageService.saveDocument(updatedDocument);

      return PaymentResult(
        success: true,
        updatedDocument: updatedDocument,
        message: 'Payment removed successfully',
      );

    } catch (e) {
      return PaymentResult(
        success: false,
        error: 'Failed to remove payment: $e',
      );
    }
  }

  /// Update payment record
  static Future<PaymentResult> updatePayment({
    required String documentId,
    required String paymentId,
    double? amount,
    DateTime? paymentDate,
    String? paymentMethod,
    String? reference,
    String? notes,
  }) async {
    try {
      // Get current document
      final document = await StorageService.getDocument(documentId);
      if (document == null) {
        return PaymentResult(
          success: false,
          error: 'Document not found',
        );
      }

      // Find the payment to update
      final paymentIndex = document.payments.indexWhere((p) => p.id == paymentId);
      if (paymentIndex == -1) {
        return PaymentResult(
          success: false,
          error: 'Payment not found',
        );
      }

      final existingPayment = document.payments[paymentIndex];
      final oldAmount = existingPayment.amount;

      // Create updated payment record
      final updatedPayment = PaymentRecord(
        id: paymentId,
        documentId: documentId,
        amount: amount ?? existingPayment.amount,
        date: paymentDate ?? existingPayment.date,
        method: paymentMethod ?? existingPayment.method,
        reference: reference ?? existingPayment.reference,
        notes: notes ?? existingPayment.notes,
        createdAt: existingPayment.createdAt,
      );

      // Validate new amount if changed
      if (amount != null && amount != oldAmount) {
        final otherPaymentsTotal = document.payments
            .where((p) => p.id != paymentId)
            .fold(0.0, (sum, p) => sum + p.amount);
        
        if (amount + otherPaymentsTotal > document.total) {
          return PaymentResult(
            success: false,
            error: 'Total payments cannot exceed document total',
          );
        }
      }

      // Update payments list
      final updatedPayments = [...document.payments];
      updatedPayments[paymentIndex] = updatedPayment;

      // Recalculate totals
      final newPaidAmount = updatedPayments.fold(0.0, (sum, p) => sum + p.amount);
      final newRemainingAmount = document.total - newPaidAmount;

      // Determine new payment status
      PaymentStatus newPaymentStatus;
      if (newRemainingAmount <= 0) {
        newPaymentStatus = PaymentStatus.paid;
      } else if (newPaidAmount > 0) {
        newPaymentStatus = PaymentStatus.partiallyPaid;
      } else {
        newPaymentStatus = PaymentStatus.pending;
      }

      // Find new last payment date
      final newLastPaymentDate = updatedPayments
          .map((p) => p.date)
          .reduce((a, b) => a.isAfter(b) ? a : b);

      // Update document
      final updatedDocument = document.copyWith(
        paidAmount: newPaidAmount,
        remainingAmount: newRemainingAmount,
        payments: updatedPayments,
        paymentStatus: newPaymentStatus,
        lastPaymentDate: newLastPaymentDate,
        updatedAt: DateTime.now(),
      );

      // Save updated document
      await StorageService.saveDocument(updatedDocument);

      return PaymentResult(
        success: true,
        paymentRecord: updatedPayment,
        updatedDocument: updatedDocument,
        message: 'Payment updated successfully',
      );

    } catch (e) {
      return PaymentResult(
        success: false,
        error: 'Failed to update payment: $e',
      );
    }
  }

  /// Get payment history for a document
  static Future<List<PaymentRecord>> getPaymentHistory(String documentId) async {
    try {
      final document = await StorageService.getDocument(documentId);
      if (document == null) return [];

      // Sort payments by date (newest first)
      final payments = [...document.payments];
      payments.sort((a, b) => b.date.compareTo(a.date));
      
      return payments;
    } catch (e) {
      return [];
    }
  }

  /// Get payment summary for a customer
  static Future<PaymentSummary> getCustomerPaymentSummary(String customerId) async {
    try {
      final documents = await StorageService.getDocumentsByCustomer(customerId);
      
      double totalBilled = 0;
      double totalPaid = 0;
      double totalOverdue = 0;
      int totalInvoices = 0;
      int paidInvoices = 0;
      int overdueInvoices = 0;
      
      final now = DateTime.now();
      
      for (final document in documents) {
        if (document.type.toLowerCase() == 'invoice') {
          totalInvoices++;
          totalBilled += document.total;
          totalPaid += document.paidAmount;
          
          if (document.paymentStatus == PaymentStatus.paid) {
            paidInvoices++;
          } else if (document.dueDate != null && now.isAfter(document.dueDate!)) {
            overdueInvoices++;
            totalOverdue += document.remainingAmount;
          }
        }
      }
      
      return PaymentSummary(
        totalBilled: totalBilled,
        totalPaid: totalPaid,
        totalOutstanding: totalBilled - totalPaid,
        totalOverdue: totalOverdue,
        totalInvoices: totalInvoices,
        paidInvoices: paidInvoices,
        overdueInvoices: overdueInvoices,
        paymentRate: totalInvoices > 0 ? (paidInvoices / totalInvoices) * 100 : 0,
        collectionEfficiency: totalBilled > 0 ? (totalPaid / totalBilled) * 100 : 0,
      );
    } catch (e) {
      return PaymentSummary.empty();
    }
  }

  /// Get overdue invoices
  static Future<List<Document>> getOverdueInvoices() async {
    try {
      final allDocuments = await StorageService.getAllDocuments();
      final now = DateTime.now();
      
      return allDocuments.where((doc) {
        return doc.type.toLowerCase() == 'invoice' &&
               doc.paymentStatus != PaymentStatus.paid &&
               doc.dueDate != null &&
               now.isAfter(doc.dueDate!);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get payment statistics for dashboard
  static Future<PaymentStats> getPaymentStatistics() async {
    try {
      final allDocuments = await StorageService.getAllDocuments();
      final now = DateTime.now();
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));
      
      double totalRevenue = 0;
      double totalOutstanding = 0;
      double totalOverdue = 0;
      double recentPayments = 0;
      int totalInvoices = 0;
      int paidInvoices = 0;
      int overdueCount = 0;
      
      for (final document in allDocuments) {
        if (document.type.toLowerCase() == 'invoice') {
          totalInvoices++;
          totalRevenue += document.total;
          totalOutstanding += document.remainingAmount;
          
          if (document.paymentStatus == PaymentStatus.paid) {
            paidInvoices++;
          }
          
          if (document.dueDate != null && now.isAfter(document.dueDate!) && 
              document.paymentStatus != PaymentStatus.paid) {
            overdueCount++;
            totalOverdue += document.remainingAmount;
          }
          
          // Calculate recent payments (last 30 days)
          for (final payment in document.payments) {
            if (payment.date.isAfter(thirtyDaysAgo)) {
              recentPayments += payment.amount;
            }
          }
        }
      }
      
      return PaymentStats(
        totalRevenue: totalRevenue,
        totalOutstanding: totalOutstanding,
        totalOverdue: totalOverdue,
        recentPayments: recentPayments,
        totalInvoices: totalInvoices,
        paidInvoices: paidInvoices,
        overdueInvoices: overdueCount,
        paymentRate: totalInvoices > 0 ? (paidInvoices / totalInvoices) * 100 : 0,
        averagePaymentTime: await _calculateAveragePaymentTime(allDocuments),
      );
    }
  }
}