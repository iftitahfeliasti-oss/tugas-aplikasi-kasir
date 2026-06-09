import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/transaction_provider.dart';
import '../../../core/config/theme.dart';
import '../../../core/utils/currency.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _selectedPeriod = 'Hari Ini';
  final List<String> _periods = ['Hari Ini', 'Minggu Ini', 'Bulan Ini'];

  DateTime get _startDate {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 'Hari Ini':
        return DateTime(now.year, now.month, now.day);
      case 'Minggu Ini':
        return now.subtract(Duration(days: now.weekday - 1));
      case 'Bulan Ini':
        return DateTime(now.year, now.month, 1);
      default:
        return now;
    }
  }

  DateTime get _endDate => DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Penjualan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pilih Periode
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Periode', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: _periods
                          .map((p) => ButtonSegment(value: p, label: Text(p)))
                          .toList(),
                      selected: {_selectedPeriod},
                      onSelectionChanged: (sel) =>
                          setState(() => _selectedPeriod = sel.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Total Pendapatan
            FutureBuilder<double>(
              future: ref
                  .read(transactionServiceProvider)
                  .getRevenue(_startDate, _endDate),
              builder: (context, snapshot) {
                final revenue = snapshot.data ?? 0;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.successColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.payments_outlined,
                              color: AppTheme.successColor, size: 32),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Total Pendapatan',
                                  style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 6),
                              Text(
                                snapshot.connectionState == ConnectionState.waiting
                                    ? '...'
                                    : formatRupiah(revenue),
                                style: Theme.of(context)
                                    .textTheme
                                    .displaySmall
                                    ?.copyWith(
                                      color: AppTheme.successColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Produk Terlaris
            Text('Produk Terlaris',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: ref
                  .read(transactionServiceProvider)
                  .getTopSellingProducts(_startDate, _endDate, 5),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final products = snapshot.data ?? [];

                if (products.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.bar_chart,
                                size: 48,
                                color: AppTheme.textSecondaryColor
                                    .withValues(alpha: 0.4)),
                            const SizedBox(height: 12),
                            const Text('Belum ada data penjualan'),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: products.asMap().entries.map((entry) {
                        final index = entry.key;
                        final product = entry.value;
                        return Column(
                          children: [
                            if (index > 0) const Divider(),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppTheme.primaryColor.withValues(alpha: 0.1),
                                child: Text(
                                  '#${index + 1}',
                                  style: const TextStyle(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(product['productName'],
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              subtitle: Text('Terjual: ${product['quantity']} unit',
                                  style: Theme.of(context).textTheme.bodySmall),
                              trailing: Text(
                                formatRupiah(product['revenue']),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: AppTheme.successColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
