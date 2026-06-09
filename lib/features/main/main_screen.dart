import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/config/theme.dart';

class MainScreen extends ConsumerWidget {
  final Widget child;

  const MainScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userDataAsync = ref.watch(currentUserDataProvider);

    return userDataAsync.when(
      data: (userData) {
        if (userData == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final isAdmin = userData.isAdmin;
        final currentIndex = _selectedIndex(context, isAdmin);

        return Scaffold(
          body: child,
          bottomNavigationBar: _buildBottomNav(
            context,
            ref,
            isAdmin,
            currentIndex,
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildBottomNav(
    BuildContext context,
    WidgetRef ref,
    bool isAdmin,
    int currentIndex,
  ) {
    // ── Item definitions ──
    final adminItems = [
      _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Beranda', route: '/'),
      _NavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long_rounded, label: 'Transaksi', route: '/transactions'),
      _NavItem(icon: Icons.widgets_outlined, activeIcon: Icons.widgets_rounded, label: 'Produk', route: '/products'),
      _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profil', route: '/profile'),
      _NavItem(icon: Icons.logout_rounded, activeIcon: Icons.logout_rounded, label: 'Keluar', route: null),
    ];

    final cashierItems = [
      _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Beranda', route: '/'),
      _NavItem(icon: Icons.shopping_cart_outlined, activeIcon: Icons.shopping_cart_rounded, label: 'Transaksi', route: '/transactions'),
      _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profil', route: '/profile'),
      _NavItem(icon: Icons.logout_rounded, activeIcon: Icons.logout_rounded, label: 'Keluar', route: null),
    ];

    final items = isAdmin ? adminItems : cashierItems;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final item = items[i];
              final isSelected = i == currentIndex;
              final isLogout = item.route == null;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (isLogout) {
                      _showLogoutDialog(context, ref);
                    } else {
                      context.go(item.route!);
                    }
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected && !isLogout
                              ? AppTheme.primaryColor.withOpacity(0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          isSelected ? item.activeIcon : item.icon,
                          size: 22,
                          color: isLogout
                              ? AppTheme.errorColor
                              : isSelected
                                  ? AppTheme.primaryColor
                                  : const Color(0xFF9CA3AF),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isLogout
                              ? AppTheme.errorColor
                              : isSelected
                                  ? AppTheme.primaryColor
                                  : const Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false, // Tidak bisa dismiss dengan tap di luar
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    ).then((confirm) async {
      if (confirm == true && context.mounted) {
        // Show loading
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Keluar...'),
                  ],
                ),
              ),
            ),
          ),
        );

        try {
          // Logout
          await ref.read(authNotifierProvider.notifier).signOut();
          
          // Tunggu sebentar untuk memastikan state berubah
          await Future.delayed(const Duration(milliseconds: 300));
          
          // Close loading dialog
          if (context.mounted) {
            Navigator.of(context, rootNavigator: true).pop();
          }
          
          // Navigate ke login (akan otomatis karena router guard)
          // Tapi kita force dengan go
          if (context.mounted) {
            context.go('/login');
          }
        } catch (e) {
          // Close loading dialog
          if (context.mounted) {
            Navigator.of(context, rootNavigator: true).pop();
          }
          
          // Show error
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Gagal keluar: $e'),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        }
      }
    });
  }

  int _selectedIndex(BuildContext context, bool isAdmin) {
    final location = GoRouterState.of(context).uri.path;
    if (isAdmin) {
      if (location == '/') return 0;
      if (location.startsWith('/transactions')) return 1;
      if (location.startsWith('/products')) return 2;
      if (location.startsWith('/profile')) return 3;
    } else {
      if (location == '/') return 0;
      if (location.startsWith('/transactions')) return 1;
      if (location.startsWith('/profile')) return 2;
    }
    return 0;
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String? route; // null = logout

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });
}
