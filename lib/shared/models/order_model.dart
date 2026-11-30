import 'cart_item_model.dart';

enum OrderState { pending, confirmed, processing, shipped, delivered, cancelled }

class OrderModel {
  final String id;
  final String buyerId;
  final String buyerName;
  final String buyerPhone;
  final String shippingAddress;
  final List<CartItemModel> items;
  final String? customBookTitle;
  final double totalAmount;
  final double deliveryFee;
  final OrderState status;
  final String paymentMethod;
  final String trackingId;
  final DateTime orderDate;

  OrderModel({
    required this.id,
    required this.buyerId,
    this.buyerName = 'App Customer',
    this.buyerPhone = '+91 98765 43210',
    required this.shippingAddress,
    this.items = const [],
    this.customBookTitle,
    required this.totalAmount,
    this.deliveryFee = 40.0,
    this.status = OrderState.pending,
    this.paymentMethod = 'Cash on Delivery',
    this.trackingId = '',
    DateTime? orderDate,
  }) : orderDate = orderDate ?? DateTime.now();

  double get grandTotal => totalAmount + deliveryFee;

  String get bookTitle =>
      customBookTitle ??
      (items.isNotEmpty ? items.first.book.title : 'ReRead Book Order');

  DateTime get createdAt => orderDate;

  String get statusString {
    switch (status) {
      case OrderState.shipped:
        return 'In Transit';
      case OrderState.delivered:
        return 'Delivered';
      case OrderState.cancelled:
        return 'Canceled';
      case OrderState.processing:
        return 'Processing';
      case OrderState.confirmed:
        return 'Confirmed';
      case OrderState.pending:
        return 'Pending';
    }
  }

  static OrderState statusFromString(String? val) {
    if (val == null) return OrderState.pending;
    final lower = val.toLowerCase();
    if (lower.contains('transit') || lower.contains('shipped')) {
      return OrderState.shipped;
    }
    if (lower.contains('deliver')) return OrderState.delivered;
    if (lower.contains('cancel')) return OrderState.cancelled;
    if (lower.contains('process')) return OrderState.processing;
    if (lower.contains('confirm')) return OrderState.confirmed;
    return OrderState.pending;
  }

  OrderModel copyWith({
    String? id,
    String? buyerId,
    String? buyerName,
    String? buyerPhone,
    String? shippingAddress,
    List<CartItemModel>? items,
    String? customBookTitle,
    double? totalAmount,
    double? deliveryFee,
    OrderState? status,
    String? paymentMethod,
    String? trackingId,
    DateTime? orderDate,
  }) {
    return OrderModel(
      id: id ?? this.id,
      buyerId: buyerId ?? this.buyerId,
      buyerName: buyerName ?? this.buyerName,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      items: items ?? this.items,
      customBookTitle: customBookTitle ?? this.customBookTitle,
      totalAmount: totalAmount ?? this.totalAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      trackingId: trackingId ?? this.trackingId,
      orderDate: orderDate ?? this.orderDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'buyerId': buyerId,
      'buyerName': buyerName,
      'buyerPhone': buyerPhone,
      'shippingAddress': shippingAddress,
      'items': items.map((i) => i.toMap()).toList(),
      'bookTitle': bookTitle,
      'totalAmount': totalAmount,
      'deliveryFee': deliveryFee,
      'status': status.name,
      'paymentMethod': paymentMethod,
      'trackingId': trackingId,
      'orderDate': orderDate.toIso8601String(),
      'createdAt': orderDate.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return OrderModel(
      id: docId ?? map['id'] ?? '',
      buyerId: map['buyerId'] ?? '',
      buyerName: map['buyerName'] ?? 'App Customer',
      buyerPhone: map['buyerPhone'] ?? '',
      shippingAddress: map['shippingAddress'] ?? '',
      items: (map['items'] as List<dynamic>? ?? [])
          .map((item) => CartItemModel.fromMap(Map<String, dynamic>.from(item)))
          .toList(),
      customBookTitle: map['bookTitle']?.toString(),
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 40.0,
      status: statusFromString(map['status']?.toString()),
      paymentMethod: map['paymentMethod'] ?? 'Cash on Delivery',
      trackingId: map['trackingId'] ?? '',
      orderDate: map['orderDate'] != null
          ? DateTime.tryParse(map['orderDate']) ?? DateTime.now()
          : (map['createdAt'] != null
              ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
              : DateTime.now()),
    );
  }
}
