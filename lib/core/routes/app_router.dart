import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/dashboard/screens/cashier_dashboard_screen.dart';
import '../../features/products/screens/products_screen.dart';
import '../../features/transactions/screens/cashier_transaction_screen.dart';
import '../../features/transactions/screens/admin_transaction_history_screen.dart';
import '../../features/transactions/screens/transaction_detail_screen.dart';
import '../../features/receipts/screens/receipts_screen.dart';
import '../../features/reports/screens/reports_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/users/screens/users_screen.dart';
import '../../features/main/main_screen.dart';
import '../../debug_role_screen.dart';
import '../../fix_user_roles.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';

class _RouterNotifier extends AsyncNotifier<void> implements Listenable {
  VoidCallback? _routerListener;

  @override
  Future<void> build() async {
    ref.listen<AsyncValue<User?>>(
      authStateProvider,
      (_, __) => _routerListener?.call(),
    );
    // Juga listen ke user data untuk redirect berbasis role
    ref.listen<AsyncValue<UserModel?>>(
      currentUserDataProvider,
      (_, __) => _routerListener?.call(),
    );
  }

  @override
  void addListener(VoidCallback listener) => _routerListener = listener;

  @override
  void removeListener(VoidCallback listener) => _routerListener = null;

  String? redirect(String location) {
    final authState = ref.read(authStateProvider);

    // Masih loading Firebase Auth
    if (authState.isLoading) return null;

    final isLoggedIn = authState.value != null;
    final isAuthRoute = location == '/login' || location == '/register';

    // Belum login → paksa ke login
    if (!isLoggedIn && !isAuthRoute) return '/login';

    // Sudah login → keluar dari halaman auth
    if (isLoggedIn && isAuthRoute) return '/';

    // Guard halaman admin-only
    if (isLoggedIn && !isAuthRoute) {
      final userData = ref.read(currentUserDataProvider).value;
      // Jika data user belum load, biarkan lewat dulu
      if (userData == null) return null;

      final adminOnlyRoutes = ['/users', '/reports', '/products'];
      final isAdminRoute = adminOnlyRoutes.any((r) => location.startsWith(r));

      if (isAdminRoute && !userData.isAdmin) {
        return '/'; // Kasir tidak bisa akses halaman admin
      }
    }

    return null;
  }
}

final _routerNotifierProvider =
    AsyncNotifierProvider<_RouterNotifier, void>(_RouterNotifier.new);

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(_routerNotifierProvider.notifier);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: notifier,
    redirect: (context, state) => notifier.redirect(state.uri.path),
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainScreen(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) {
              // Gunakan ref dari router untuk cek role
              final container = ProviderScope.containerOf(context);
              final userData = container.read(currentUserDataProvider).value;
              
              // Redirect berdasarkan role
              if (userData?.isAdmin == true) {
                return const DashboardScreen(); // Admin dashboard
              } else {
                return const CashierDashboardScreen(); // Kasir dashboard
              }
            },
          ),
          // Admin only
          GoRoute(
            path: '/products',
            builder: (context, state) => const ProductsScreen(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const UsersScreen(),
          ),
          // Shared - role-based routing
          GoRoute(
            path: '/transactions',
            builder: (context, state) {
              // Route berdasarkan role
              final container = ProviderScope.containerOf(context);
              final userData = container.read(currentUserDataProvider).value;
              
              if (userData?.isAdmin == true) {
                return const AdminTransactionHistoryScreen(); // Admin: history only
              } else {
                return const CashierTransactionScreen(); // Kasir: full transaction flow
              }
            },
          ),
          GoRoute(
            path: '/transactions/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return TransactionDetailScreen(transactionId: id);
            },
          ),
          GoRoute(
            path: '/receipts',
            builder: (context, state) => const ReceiptsScreen(),
          ),
          GoRoute(
            path: '/receipts/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return TransactionDetailScreen(transactionId: id);
            },
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/debug-role',
            builder: (context, state) => const DebugRoleScreen(),
          ),
          GoRoute(
            path: '/fix-roles',
            builder: (context, state) => const FixUserRolesScreen(),
          ),
        ],
      ),
    ],
  );
});
