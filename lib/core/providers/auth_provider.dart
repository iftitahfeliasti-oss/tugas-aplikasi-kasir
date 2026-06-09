import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final currentUserDataProvider = FutureProvider.autoDispose<UserModel?>((ref) async {
  // Auto dispose agar selalu fetch fresh data
  final authService = ref.watch(authServiceProvider);
  
  // Listen ke auth state changes
  final authState = ref.watch(authStateProvider);
  
  // Jika tidak ada user, return null
  if (authState.value == null) return null;
  
  return await authService.getCurrentUserData();
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AsyncValue.loading()) {
    _authService.authStateChanges.listen((user) {
      state = AsyncValue.data(user);
    });
  }

  Future<void> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      // state akan diupdate otomatis oleh listener authStateChanges di constructor
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow; // agar screen bisa catch dan tampilkan pesan error
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        name: name,
        role: role,
      );
      // state akan diupdate otomatis oleh listener authStateChanges di constructor
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow; // agar screen bisa catch dan tampilkan pesan error
    }
  }

  Future<void> signOut() async {
    try {
      // Set state ke loading dulu
      state = const AsyncValue.loading();
      
      // Logout dari Firebase
      await _authService.signOut();
      
      // Set state ke null (tidak ada user)
      state = const AsyncValue.data(null);
      
      // Force delay untuk memastikan state sudah berubah
      await Future.delayed(const Duration(milliseconds: 200));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
