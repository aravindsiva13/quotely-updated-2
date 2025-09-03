
// // data/models/customer.dart
// class Customer {
//   final String id;
//   final String name;
//   final String email;
//   final String phone;
//   final String address;
//   final String city;
//   final String state;
//   final String country;
//   final String zipCode;
//   final String notes;
//   final DateTime createdAt;

//   Customer({
//     required this.id,
//     required this.name,
//     this.email = '',
//     this.phone = '',
//     this.address = '',
//     this.city = '',
//     this.state = '',
//     this.country = '',
//     this.zipCode = '',
//     this.notes = '',
//     required this.createdAt,
//   });

//   factory Customer.fromJson(Map<String, dynamic> json) {
//     return Customer(
//       id: json['id'],
//       name: json['name'],
//       email: json['email'] ?? '',
//       phone: json['phone'] ?? '',
//       address: json['address'] ?? '',
//       city: json['city'] ?? '',
//       state: json['state'] ?? '',
//       country: json['country'] ?? '',
//       zipCode: json['zip_code'] ?? '',
//       notes: json['notes'] ?? '',
//       createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at']),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//       'email': email,
//       'phone': phone,
//       'address': address,
//       'city': city,
//       'state': state,
//       'country': country,
//       'zip_code': zipCode,
//       'notes': notes,
//       'created_at': createdAt.millisecondsSinceEpoch,
//     };
//   }

//   Customer copyWith({
//     String? id,
//     String? name,
//     String? email,
//     String? phone,
//     String? address,
//     String? city,
//     String? state,
//     String? country,
//     String? zipCode,
//     String? notes,
//     DateTime? createdAt,
//   }) {
//     return Customer(
//       id: id ?? this.id,
//       name: name ?? this.name,
//       email: email ?? this.email,
//       phone: phone ?? this.phone,
//       address: address ?? this.address,
//       city: city ?? this.city,
//       state: state ?? this.state,
//       country: country ?? this.country,
//       zipCode: zipCode ?? this.zipCode,
//       notes: notes ?? this.notes,
//       createdAt: createdAt ?? this.createdAt,
//     );
//   }

//   String get fullAddress {
//     List<String> addressParts = [];
//     if (address.isNotEmpty) addressParts.add(address);
//     if (city.isNotEmpty) addressParts.add(city);
//     if (state.isNotEmpty) addressParts.add(state);
//     if (zipCode.isNotEmpty) addressParts.add(zipCode);
//     if (country.isNotEmpty) addressParts.add(country);
//     return addressParts.join(', ');
//   }
// }



//2


// lib/data/models/customer.dart - ENHANCED WITH CURRENCY SUPPORT
class Customer {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  
  // Multi-currency support
  final String preferredCurrency;
  final String preferredCurrencySymbol;
  
  // Additional business fields
  final String? companyName;
  final String? contactPerson;
  final String? website;
  final String? taxId;
  final String? businessType;
  
  // Customer settings
  final String paymentTerms;
  final double creditLimit;
  final bool isActive;
  
  // Customer statistics (computed from documents)
  final double totalBilled;
  final double totalPaid;
  final double outstandingAmount;
  final int totalDocuments;
  final DateTime? lastTransactionDate;

  Customer({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.address = '',
    this.city = '',
    this.state = '',
    this.country = '',
    this.zipCode = '',
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.preferredCurrency = 'USD',
    this.preferredCurrencySymbol = '\$',
    this.companyName,
    this.contactPerson,
    this.website,
    this.taxId,
    this.businessType,
    this.paymentTerms = 'Net 30 days',
    this.creditLimit = 0.0,
    this.isActive = true,
    this.totalBilled = 0.0,
    this.totalPaid = 0.0,
    this.outstandingAmount = 0.0,
    this.totalDocuments = 0,
    this.lastTransactionDate,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      zipCode: json['zip_code'] ?? '',
      notes: json['notes'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['created_at'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      updatedAt: json['updated_at'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(json['updated_at'])
        : null,
      // Multi-currency fields
      preferredCurrency: json['preferred_currency'] ?? 'USD',
      preferredCurrencySymbol: json['preferred_currency_symbol'] ?? '\$',
      // Additional business fields
      companyName: json['company_name'],
      contactPerson: json['contact_person'],
      website: json['website'],
      taxId: json['tax_id'],
      businessType: json['business_type'],
      // Customer settings
      paymentTerms: json['payment_terms'] ?? 'Net 30 days',
      creditLimit: (json['credit_limit'] ?? 0.0).toDouble(),
      isActive: json['is_active'] ?? true,
      // Statistics
      totalBilled: (json['total_billed'] ?? 0.0).toDouble(),
      totalPaid: (json['total_paid'] ?? 0.0).toDouble(),
      outstandingAmount: (json['outstanding_amount'] ?? 0.0).toDouble(),
      totalDocuments: json['total_documents'] ?? 0,
      lastTransactionDate: json['last_transaction_date'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(json['last_transaction_date'])
        : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'zip_code': zipCode,
      'notes': notes,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt?.millisecondsSinceEpoch,
      // Multi-currency fields
      'preferred_currency': preferredCurrency,
      'preferred_currency_symbol': preferredCurrencySymbol,
      // Additional business fields
      'company_name': companyName,
      'contact_person': contactPerson,
      'website': website,
      'tax_id': taxId,
      'business_type': businessType,
      // Customer settings
      'payment_terms': paymentTerms,
      'credit_limit': creditLimit,
      'is_active': isActive,
      // Statistics
      'total_billed': totalBilled,
      'total_paid': totalPaid,
      'outstanding_amount': outstandingAmount,
      'total_documents': totalDocuments,
      'last_transaction_date': lastTransactionDate?.millisecondsSinceEpoch,
    };
  }

  Customer copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? city,
    String? state,
    String? country,
    String? zipCode,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? preferredCurrency,
    String? preferredCurrencySymbol,
    String? companyName,
    String? contactPerson,
    String? website,
    String? taxId,
    String? businessType,
    String? paymentTerms,
    double? creditLimit,
    bool? isActive,
    double? totalBilled,
    double? totalPaid,
    double? outstandingAmount,
    int? totalDocuments,
    DateTime? lastTransactionDate,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      zipCode: zipCode ?? this.zipCode,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      preferredCurrencySymbol: preferredCurrencySymbol ?? this.preferredCurrencySymbol,
      companyName: companyName ?? this.companyName,
      contactPerson: contactPerson ?? this.contactPerson,
      website: website ?? this.website,
      taxId: taxId ?? this.taxId,
      businessType: businessType ?? this.businessType,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      creditLimit: creditLimit ?? this.creditLimit,
      isActive: isActive ?? this.isActive,
      totalBilled: totalBilled ?? this.totalBilled,
      totalPaid: totalPaid ?? this.totalPaid,
      outstandingAmount: outstandingAmount ?? this.outstandingAmount,
      totalDocuments: totalDocuments ?? this.totalDocuments,
      lastTransactionDate: lastTransactionDate ?? this.lastTransactionDate,
    );
  }

  // Helper methods
  String get displayName => companyName?.isNotEmpty == true ? companyName! : name;
  
  String get fullAddress {
    final parts = <String>[];
    if (address.isNotEmpty) parts.add(address);
    
    final cityStateParts = <String>[];
    if (city.isNotEmpty) cityStateParts.add(city);
    if (state.isNotEmpty) cityStateParts.add(state);
    if (cityStateParts.isNotEmpty) {
      String cityState = cityStateParts.join(', ');
      if (zipCode.isNotEmpty) cityState += ' $zipCode';
      parts.add(cityState);
    }
    
    if (country.isNotEmpty) parts.add(country);
    
    return parts.join('\n');
  }
  
  bool get hasOutstandingAmount => outstandingAmount > 0;
  
  bool get isOverCreditLimit => creditLimit > 0 && outstandingAmount > creditLimit;
  
  String get creditStatus {
    if (creditLimit <= 0) return 'No credit limit';
    if (isOverCreditLimit) return 'Over credit limit';
    if (outstandingAmount >= creditLimit * 0.9) return 'Near credit limit';
    return 'Within credit limit';
  }
  
  double get collectionEfficiency {
    if (totalBilled == 0) return 0.0;
    return (totalPaid / totalBilled) * 100;
  }

  bool get hasCompleteAddress {
    return address.isNotEmpty && city.isNotEmpty && country.isNotEmpty;
  }

  bool get hasCompleteContactInfo {
    return email.isNotEmpty || phone.isNotEmpty;
  }

  bool get isProfileComplete {
    return name.isNotEmpty && hasCompleteContactInfo && hasCompleteAddress;
  }
}