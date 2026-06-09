import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/transaction_service.dart';
import '../models/transaction_model.dart';

final transactionServiceProvider = Provider<TransactionService>((ref) => TransactionService());

final transactionsProvider = StreamProvider<List<TransactionModel>>((ref) {
  return ref.watch(transactionServiceProvider).getTransactions();
});

final transactionsByCashierProvider = StreamProvider.family<List<TransactionModel>, String>((ref, cashierId) {
  return ref.watch(transactionServiceProvider).getTransactionsByCashier(cashierId);
});

final todayTransactionsProvider = StreamProvider<List<TransactionModel>>((ref) {
  return ref.watch(transactionServiceProvider).getTodayTransactions();
});

final transactionByIdProvider = FutureProvider.family<TransactionModel?, String>((ref, id) async {
  return await ref.watch(transactionServiceProvider).getTransactionById(id);
});

final todayRevenueProvider = FutureProvider<double>((ref) async {
  return await ref.watch(transactionServiceProvider).getTodayRevenue();
});

// Provider untuk semua transaksi (untuk admin)
final allTransactionsProvider = StreamProvider<List<TransactionModel>>((ref) {
  return ref.watch(transactionServiceProvider).getTransactions();
});
