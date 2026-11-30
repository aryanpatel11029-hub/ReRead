enum PaymentMethodType { upi, qrCode, card, wallet, netBanking, cod }

class PaymentMethodModel {
  final String id;
  final PaymentMethodType type;
  final String title;
  final String subtitle;
  final String? cardNumber;
  final String? cardHolder;
  final String? expiry;
  final String? cardBrand; // Visa, Mastercard, RuPay
  final String? upiId;
  final String? bankName;
  final double? walletBalance;
  final bool isDefault;

  const PaymentMethodModel({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.cardNumber,
    this.cardHolder,
    this.expiry,
    this.cardBrand,
    this.upiId,
    this.bankName,
    this.walletBalance,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'subtitle': subtitle,
      'cardNumber': cardNumber,
      'cardHolder': cardHolder,
      'expiry': expiry,
      'cardBrand': cardBrand,
      'upiId': upiId,
      'bankName': bankName,
      'walletBalance': walletBalance,
      'isDefault': isDefault,
    };
  }

  factory PaymentMethodModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return PaymentMethodModel(
      id: docId ?? map['id'] ?? '',
      type: PaymentMethodType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => PaymentMethodType.card,
      ),
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      cardNumber: map['cardNumber'],
      cardHolder: map['cardHolder'],
      expiry: map['expiry'],
      cardBrand: map['cardBrand'],
      upiId: map['upiId'],
      bankName: map['bankName'],
      walletBalance: (map['walletBalance'] as num?)?.toDouble(),
      isDefault: map['isDefault'] ?? false,
    );
  }

  PaymentMethodModel copyWith({
    String? id,
    PaymentMethodType? type,
    String? title,
    String? subtitle,
    String? cardNumber,
    String? cardHolder,
    String? expiry,
    String? cardBrand,
    String? upiId,
    String? bankName,
    double? walletBalance,
    bool? isDefault,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      cardNumber: cardNumber ?? this.cardNumber,
      cardHolder: cardHolder ?? this.cardHolder,
      expiry: expiry ?? this.expiry,
      cardBrand: cardBrand ?? this.cardBrand,
      upiId: upiId ?? this.upiId,
      bankName: bankName ?? this.bankName,
      walletBalance: walletBalance ?? this.walletBalance,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
