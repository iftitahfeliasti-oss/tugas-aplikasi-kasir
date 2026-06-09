import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/product_provider.dart';
import '../../../core/providers/transaction_provider.dart';
import '../../../core/config/theme.dart';
import '../../../core/utils/currency.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/recent_transaction_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userDataAsync = ref.watch(currentUserDataProvider);
    final productsAsync = ref.watch(productsProvider);
    final todayTransactionsAsync = ref.watch(todayTransactionsProvider);
    final todayRevenueAsync = ref.watch(todayRevenueProvider);
    final lowStockAsync = ref.watch(lowStockProductsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dasbor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(productsProvider);
          ref.invalidate(todayTransactionsProvider);
          ref.invalidate(todayRevenueProvider);
          ref.invalidate(lowStockProductsProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: userDataAsync.when(
            data: (userData) {
              if (userData == null) return const SizedBox.shrink();
              final isAdmin = userData.isAdmin;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Welcome Banner ──
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selamat datang,',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: Colors.white70),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userData.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isAdmin
                                    ? Icons.admin_panel_settings
                                    : Icons.point_of_sale,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                userData.role.displayName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Statistik ──
                  Text('Statistik Hari Ini',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      // Total Produk (hanya admin)
                      if (isAdmin)
                        productsAsync.when(
                          data: (p) => StatCard(
                            title: 'Total Produk',
                            value: p.length.toString(),
                            icon: Icons.inventory_2,
                            color: AppTheme.primaryColor,
                          ),
                          loading: () => const StatCard(
                              title: 'Total Produk',
                              value: '...',
                              icon: Icons.inventory_2,
                              color: AppTheme.primaryColor),
                          error: (_, __) => const StatCard(
                              title: 'Total Produk',
                              value: '-',
                              icon: Icons.inventory_2,
                              color: AppTheme.primaryColor),
                        ),
                      // Transaksi Hari Ini
                      todayTransactionsAsync.when(
                        data: (t) => StatCard(
                          title: 'Transaksi Hari Ini',
                          value: t.length.toString(),
                          icon: Icons.receipt_long,
                          color: AppTheme.successColor,
                        ),
                        loading: () => const StatCard(
                            title: 'Transaksi Hari Ini',
                            value: '...',
                            icon: Icons.receipt_long,
                            color: AppTheme.successColor),
                        error: (_, __) => const StatCard(
                            title: 'Transaksi Hari Ini',
                            value: '-',
                            icon: Icons.receipt_long,
                            color: AppTheme.successColor),
                      ),
                      // Pendapatan Hari Ini
                      todayRevenueAsync.when(
                        data: (rev) => StatCard(
                          title: 'Pendapatan Hari Ini',
                          value: formatRupiah(rev),
                          icon: Icons.payments_outlined,
                          color: AppTheme.warningColor,
                        ),
                        loading: () => const StatCard(
                            title: 'Pendapatan Hari Ini',
                            value: '...',
                            icon: Icons.payments_outlined,
                            color: AppTheme.warningColor),
                        error: (_, __) => const StatCard(
                            title: 'Pendapatan Hari Ini',
                            value: '-',
                            icon: Icons.payments_outlined,
                            color: AppTheme.warningColor),
                      ),
                      // Stok Menipis (hanya admin)
                      if (isAdmin)
                        lowStockAsync.when(
                          data: (ls) => StatCard(
                            title: 'Stok Menipis',
                            value: ls.length.toString(),
                            icon: Icons.warning_amber,
                            color: AppTheme.errorColor,
                          ),
                          loading: () => const StatCard(
                              title: 'Stok Menipis',
                              value: '...',
                              icon: Icons.warning_amber,
                              color: AppTheme.errorColor),
                          error: (_, __) => const StatCard(
                              title: 'Stok Menipis',
                              value: '-',
                              icon: Icons.warning_amber,
                              color: AppTheme.errorColor),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Aksi Cepat ──
                  Text('Aksi Cepat',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: isAdmin ? 3 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.0,
                    children: [
                      QuickActionCard(
                        icon: Icons.shopping_cart,
                        label: 'Transaksi Baru',
                        color: AppTheme.primaryColor,
                        onTap: () => context.go('/transactions'),
                      ),
                      QuickActionCard(
                        icon: Icons.description,
                        label: 'Struk',
                        color: AppTheme.successColor,
                        onTap: () => context.go('/receipts'),
                      ),
                      if (isAdmin) ...[
                        QuickActionCard(
                          icon: Icons.inventory_2,
                          label: 'Produk',
                          color: AppTheme.secondaryColor,
                          onTap: () => context.go('/products'),
                        ),
                        QuickActionCard(
                          icon: Icons.people,
                          label: 'Pengguna',
                          color: AppTheme.warningColor,
                          onTap: () => context.go('/users'),
                        ),
                        QuickActionCard(
                          icon: Icons.analytics,
                          label: 'Laporan',
                          color: AppTheme.errorColor,
                          onTap: () => context.go('/reports'),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Transaksi Terbaru ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Transaksi Terbaru',
                          style: Theme.of(context).textTheme.titleLarge),
                      TextButton(
                        onPressed: () => context.go('/transactions'),
                        child: const Text('Lihat Semua'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  todayTransactionsAsync.when(
                    data: (transactions) {
                      if (transactions.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(32),
                          alignment: Alignment.center,
                          child: Column(
                            children: [
                              Icon(Icons.receipt_long_outlined,
                                  size: 48,
                                  color: AppTheme.textSecondaryColor
                                      .withValues(alpha: 0.5)),
                              const SizedBox(height: 12),
                              const Text('Belum ada transaksi hari ini'),
                            ],
                          ),
                        );
                      }
                      final count =
                          transactions.length > 5 ? 5 : transactions.length;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: count,
                        itemBuilder: (context, index) =>
                            RecentTransactionCard(
                                transaction: transactions[index]),
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),
        ),
      ),
    );
  }
}
