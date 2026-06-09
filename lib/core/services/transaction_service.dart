import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';
import '../models/cart_item.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create transaction
  Future<String> createTransaction({
    required String cashierId,
    required String cashierName,
    required List<CartItem> items,
    required double cashPaid,
  }) async {
    final totalAmount = items.fold<double>(
      0,
      (accum, item) => accum + item.subtotal,
    );
    final changeAmount = cashPaid - totalAmount;

    // Create transaction document
    final transactionRef = await _firestore.collection('transactions').add({
      'cashierId': cashierId,
      'cashierName': cashierName,
      'totalAmount': totalAmount,
      'cashPaid': cashPaid,
      'changeAmount': changeAmount,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Create transaction items
    for (var item in items) {
      await _firestore.collection('transaction_items').add({
        'transactionId': transactionRef.id,
        'productId': item.product.id,
        'productName': item.product.name,
        'quantity': item.quantity,
        'price': item.product.price,
        'subtotal': item.subtotal,
      });
    }

    return transactionRef.id;
  }

  // Get all transactions
  Stream<List<TransactionModel>> getTransactions() {
    return _firestore
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromFirestore(doc))
            .toList());
  }

  // Get transactions by cashier
  Stream<List<TransactionModel>> getTransactionsByCashier(String cashierId) {
    return _firestore
        .collection('transactions')
        .where('cashierId', isEqualTo: cashierId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromFirestore(doc))
            .toList());
  }

  // Get transaction by ID with items
  Future<TransactionModel?> getTransactionById(String id) async {
    final doc = await _firestore.collection('transactions').doc(id).get();
    if (!doc.exists) return null;

    final transaction = TransactionModel.fromFirestore(doc);
    final items = await getTransactionItems(id);

    return transaction.copyWith(items: items);
  }

  // Get transaction items
  Future<List<TransactionItem>> getTransactionItems(String transactionId) async {
    final snapshot = await _firestore
        .collection('transaction_items')
        .where('transactionId', isEqualTo: transactionId)
        .get();

    return snapshot.docs
        .map((doc) => TransactionItem.fromFirestore(doc))
        .toList();
  }

  // Get today's transactions
  Stream<List<TransactionModel>> getTodayTransactions() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);

    return _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromFirestore(doc))
            .toList());
  }

  // Get transactions by date range
  Stream<List<TransactionModel>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) {
    return _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TransactionModel.fromFirestore(doc))
            .toList());
  }

  // Get revenue by date range
  Future<double> getRevenue(DateTime startDate, DateTime endDate) async {
    final snapshot = await _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .get();

    return snapshot.docs.fold<double>(
      0,
      (accum, doc) => accum + (doc.data()['totalAmount'] ?? 0).toDouble(),
    );
  }

  // Get today's revenue
  Future<double> getTodayRevenue() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return await getRevenue(startOfDay, endOfDay);
  }

  // Get top selling products
  Future<List<Map<String, dynamic>>> getTopSellingProducts(
    DateTime startDate,
    DateTime endDate,
    int limit,
  ) async {
    final transactionsSnapshot = await _firestore
        .collection('transactions')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .get();

    final transactionIds = transactionsSnapshot.docs.map((doc) => doc.id).toList();

    if (transactionIds.isEmpty) return [];

    final itemsSnapshot = await _firestore
        .collection('transaction_items')
        .where('transactionId', whereIn: transactionIds)
        .get();

    final productSales = <String, Map<String, dynamic>>{};

    for (var doc in itemsSnapshot.docs) {
      final data = doc.data();
      final productId = data['productId'];
      final quantity = data['quantity'] ?? 0;
      final subtotal = (data['subtotal'] ?? 0).toDouble();

      if (productSales.containsKey(productId)) {
        productSales[productId]!['quantity'] += quantity;
        productSales[productId]!['revenue'] += subtotal;
      } else {
        productSales[productId] = {
          'productName': data['productName'],
          'quantity': quantity,
          'revenue': subtotal,
        };
      }
    }

    final sortedProducts = productSales.entries.toList()
      ..sort((a, b) => b.value['quantity'].compareTo(a.value['quantity']));

    return sortedProducts.take(limit).map((entry) => {
          'productName': entry.value['productName'],
          'quantity': entry.value['quantity'],
          'revenue': entry.value['revenue'],
        }).toList();
  }
}
