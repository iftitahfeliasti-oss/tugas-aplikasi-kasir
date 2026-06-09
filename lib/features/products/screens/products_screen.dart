import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/product_provider.dart';
import '../../../core/config/theme.dart';
import '../../../core/utils/currency.dart';
import '../widgets/add_product_bottom_sheet.dart';
import '../widgets/edit_product_bottom_sheet.dart';

// Peta label → key Firestore
const _kCategories = <Map<String, dynamic>>[
  {'label': 'Semua', 'key': null},
  {'label': 'Makanan', 'key': 'Food'},
  {'label': 'Minuman', 'key': 'Beverages'},
  {'label': 'Snack', 'key': 'Snacks'},
  {'label': 'Elektronik', 'key': 'Electronics'},
  {'label': 'Lainnya', 'key': 'Others'},
];

// Ikon warna per kategori agar mirip contoh
const _kCategoryColors = {
  null: Color(0xFF4F46E5),       // Semua – indigo
  'Food': Color(0xFFEF4444),     // Makanan – merah
  'Beverages': Color(0xFF06B6D4), // Minuman – cyan
  'Snacks': Color(0xFFF59E0B),   // Snack – amber
  'Electronics': Color(0xFF8B5CF6), // Elektronik – violet
  'Others': Color(0xFF6B7280),   // Lainnya – abu
};

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddProductSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddProductBottomSheet(),
    );
  }

  void _showEditSheet(product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditProductBottomSheet(product: product),
    );
  }

  Future<void> _confirmDelete(String productId, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Produk'),
        content: const Text('Apakah Anda yakin ingin menghapus produk ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      try {
        await ref.read(productServiceProvider).deleteProduct(productId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Produk berhasil dihapus'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menghapus: $e'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final productsAsync = _searchQuery.isNotEmpty
        ? ref.watch(searchProductsProvider(_searchQuery))
        : selectedCategory != null
            ? ref.watch(productsByCategoryProvider(selectedCategory))
            : ref.watch(productsProvider);

    final allProductsAsync = ref.watch(productsProvider);
    final lowStockAsync = ref.watch(lowStockProductsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // ── Gradient App Bar ──
          SliverAppBar(
            expandedHeight: 80,
            pinned: true,
            backgroundColor: const Color(0xFF3730A3),
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
            ),
            title: allProductsAsync.when(
              data: (products) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daftar Produk',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    '${products.length} item tersimpan',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              loading: () => const Text(
                'Daftar Produk',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              error: (_, __) => const Text(
                'Daftar Produk',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: _showAddProductSheet,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 22),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF3730A3), Color(0xFF4F46E5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
        ],
        body: Column(
          children: [
            // ── Stats Bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  // Total Produk
                  Expanded(
                    child: allProductsAsync.when(
                      data: (p) => _StatBox(
                        value: '${p.length}',
                        label: 'Total Produk',
                        icon: Icons.widgets_rounded,
                        iconBg: const Color(0xFFEEF2FF),
                        iconColor: const Color(0xFF4F46E5),
                      ),
                      loading: () => const _StatBox(
                        value: '...',
                        label: 'Total Produk',
                        icon: Icons.widgets_rounded,
                        iconBg: Color(0xFFEEF2FF),
                        iconColor: Color(0xFF4F46E5),
                      ),
                      error: (_, __) => const _StatBox(
                        value: '-',
                        label: 'Total Produk',
                        icon: Icons.widgets_rounded,
                        iconBg: Color(0xFFEEF2FF),
                        iconColor: Color(0xFF4F46E5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Stok Menipis
                  Expanded(
                    child: lowStockAsync.when(
                      data: (ls) => _StatBox(
                        value: '${ls.length}',
                        label: 'Stok Menipis',
                        icon: Icons.warning_amber_rounded,
                        iconBg: const Color(0xFFFEF2F2),
                        iconColor: const Color(0xFFEF4444),
                      ),
                      loading: () => const _StatBox(
                        value: '...',
                        label: 'Stok Menipis',
                        icon: Icons.warning_amber_rounded,
                        iconBg: Color(0xFFFEF2F2),
                        iconColor: Color(0xFFEF4444),
                      ),
                      error: (_, __) => const _StatBox(
                        value: '-',
                        label: 'Stok Menipis',
                        icon: Icons.warning_amber_rounded,
                        iconBg: Color(0xFFFEF2F2),
                        iconColor: Color(0xFFEF4444),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Kategori
                  Expanded(
                    child: allProductsAsync.when(
                      data: (p) {
                        final cats =
                            p.map((e) => e.category).toSet().length;
                        return _StatBox(
                          value: '$cats',
                          label: 'Kategori',
                          icon: Icons.bookmark_rounded,
                          iconBg: const Color(0xFFFFF7ED),
                          iconColor: const Color(0xFFF97316),
                        );
                      },
                      loading: () => const _StatBox(
                        value: '...',
                        label: 'Kategori',
                        icon: Icons.bookmark_rounded,
                        iconBg: Color(0xFFFFF7ED),
                        iconColor: Color(0xFFF97316),
                      ),
                      error: (_, __) => const _StatBox(
                        value: '-',
                        label: 'Kategori',
                        icon: Icons.bookmark_rounded,
                        iconBg: Color(0xFFFFF7ED),
                        iconColor: Color(0xFFF97316),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Search Bar ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari nama produk atau kategori...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(Icons.search,
                      color: Color(0xFF9CA3AF), size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 14, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: AppTheme.primaryColor, width: 1.5),
                  ),
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),
            const SizedBox(height: 14),

            // ── Category Chips ──
            SizedBox(
              height: 42,
              child: allProductsAsync.when(
                data: (allProducts) => ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _kCategories.length,
                  itemBuilder: (ctx, i) {
                    final cat = _kCategories[i];
                    final key = cat['key'] as String?;
                    final label = cat['label'] as String;
                    final isSelected = selectedCategory == key;
                    final catColor = _kCategoryColors[key] ??
                        AppTheme.primaryColor;

                    // Hitung jumlah produk per kategori
                    final count = key == null
                        ? allProducts.length
                        : allProducts
                            .where((p) => p.category == key)
                            .length;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          ref
                              .read(selectedCategoryProvider.notifier)
                              .state = isSelected ? null : key;
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? catColor : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: isSelected
                                ? Border.all(color: catColor)
                                : Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (i == 0)
                                Icon(Icons.grid_view_rounded,
                                    size: 14,
                                    color: isSelected
                                        ? Colors.white
                                        : catColor)
                              else
                                Icon(
                                  _categoryIcon(key),
                                  size: 14,
                                  color:
                                      isSelected ? Colors.white : catColor,
                                ),
                              const SizedBox(width: 6),
                              Text(
                                label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF374151),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$count',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white.withOpacity(0.85)
                                      : catColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                loading: () => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2)),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 12),

            // ── Product List ──
            Expanded(
              child: productsAsync.when(
                data: (products) {
                  if (products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.06),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.inventory_2_outlined,
                              size: 48,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Produk tidak ditemukan',
                            style: TextStyle(
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: _showAddProductSheet,
                            icon: const Icon(Icons.add),
                            label: const Text('Tambah Produk'),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: products.length,
                    itemBuilder: (ctx, index) {
                      final product = products[index];
                      final catColor =
                          _kCategoryColors[product.category] ??
                              AppTheme.primaryColor;
                      final catLabel = _kCategories
                          .firstWhere(
                            (c) => c['key'] == product.category,
                            orElse: () =>
                                {'label': product.category, 'key': product.category},
                          )['label'] as String;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Info produk
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Nama + badge kategori
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          product.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                            color: Color(0xFF111827),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: catColor.withOpacity(0.12),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              _categoryIcon(product.category),
                                              size: 11,
                                              color: catColor,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              catLabel,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: catColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  // Deskripsi
                                  if (product.description.isNotEmpty)
                                    Text(
                                      product.description,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF9CA3AF),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  const SizedBox(height: 8),
                                  // Harga
                                  Text(
                                    formatRupiah(product.price),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Stok
                                  Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: product.isLowStock
                                              ? AppTheme.errorColor
                                              : AppTheme.successColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'Stok: ${product.stock}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: product.isLowStock
                                              ? AppTheme.errorColor
                                              : const Color(0xFF6B7280),
                                          fontWeight: product.isLowStock
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                      ),
                                      if (product.isLowStock) ...[
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: AppTheme.errorColor
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: const Text(
                                            'Menipis',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: AppTheme.errorColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Action buttons
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Edit
                                GestureDetector(
                                  onTap: () => _showEditSheet(product),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEEF2FF),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.edit_outlined,
                                      size: 17,
                                      color: Color(0xFF4F46E5),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // Hapus
                                GestureDetector(
                                  onTap: () =>
                                      _confirmDelete(product.id, ref),
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF2F2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 17,
                                      color: Color(0xFFEF4444),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) =>
                    Center(child: Text('Terjadi kesalahan: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String? category) {
    switch (category) {
      case 'Food':
        return Icons.close; // X seperti di contoh
      case 'Beverages':
        return Icons.local_cafe_rounded;
      case 'Snacks':
        return Icons.cookie_outlined;
      case 'Electronics':
        return Icons.devices_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}

// ── Stat Box Widget ──
class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _StatBox({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF9CA3AF),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
