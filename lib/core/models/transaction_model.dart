import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String cashierId;
  final String cashierName;
  final double totalAmount;
  final double cashPaid;
  final double changeAmount;
  final DateTime createdAt;
  final List<TransactionItem> items;

  TransactionModel({
    required this.id,
    required this.cashierId,
    required this.cashierName,
    required this.totalAmount,
    required this.cashPaid,
    required this.changeAmount,
    required this.createdAt,
    this.items = const [],
  });

  factory TransactionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TransactionModel(
      id: doc.id,
      cashierId: data['cashierId'] ?? '',
      cashierName: data['cashierName'] ?? '',
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      cashPaid: (data['cashPaid'] ?? 0).toDouble(),
      changeAmount: (data['changeAmount'] ?? 0).toDouble(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'cashierId': cashierId,
      'cashierName': cashierName,
      'totalAmount': totalAmount,
      'cashPaid': cashPaid,
      'changeAmount': changeAmount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  TransactionModel copyWith({
    String? id,
    String? cashierId,
    String? cashierName,
    double? totalAmount,
    double? cashPaid,
    double? changeAmount,
    DateTime? createdAt,
    List<TransactionItem>? items,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      cashierId: cashierId ?? this.cashierId,
      cashierName: cashierName ?? this.cashierName,
      totalAmount: totalAmount ?? this.totalAmount,
      cashPaid: cashPaid ?? this.cashPaid,
      changeAmount: changeAmount ?? this.changeAmount,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }
}

class TransactionItem {
  final String id;
  final String transactionId;
  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final double subtotal;

  TransactionItem({
    required this.id,
    required this.transactionId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.subtotal,
  });

  factory TransactionItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TransactionItem(
      id: doc.id,
      transactionId: data['transactionId'] ?? '',
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      quantity: data['quantity'] ?? 0,
      price: (data['price'] ?? 0).toDouble(),
      subtotal: (data['subtotal'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'transactionId': transactionId,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
      'subtotal': subtotal,
    };
  }

  TransactionItem copyWith({
    String? id,
    String? transactionId,
    String? productId,
    String? productName,
    int? quantity,
    double? price,
    double? subtotal,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      subtotal: subtotal ?? this.subtotal,
    );
  }
}
