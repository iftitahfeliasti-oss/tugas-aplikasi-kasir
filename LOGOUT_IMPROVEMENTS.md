# Perbaikan Logout - End Session

## Masalah Sebelumnya
- Logout tidak benar-benar end session
- Akun masih "gantung" setelah logout
- Auth state tidak ter-clear dengan benar
- Kadang tidak redirect ke login

## Perubahan yang Dilakukan

### 1. Auth Service (`lib/core/services/auth_service.dart`)
**Sebelum:**
```dart
Future<void> signOut() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('rememberMe');
  await prefs.remove('userEmail');
  await _auth.signOut();
}
```

**Sesudah:**
```dart
Future<void> signOut() async {
  try {
    // Clear SEMUA shared preferences (bukan hanya rememberMe)
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    // Sign out dari Firebase Auth
    await _auth.signOut();
    
    // Delay untuk memastikan state sudah ter-clear
    await Future.delayed(const Duration(milliseconds: 100));
  } catch (e) {
    // Pastikan tetap sign out meskipun ada error
    await _auth.signOut();
    rethrow;
  }
}
```

**Perbaikan:**
- ✅ `prefs.clear()` menghapus SEMUA data local storage
- ✅ Error handling yang lebih baik
- ✅ Delay untuk memastikan state berubah
- ✅ Force sign out meskipun ada error

### 2. Auth Provider (`lib/core/providers/auth_provider.dart`)

**Perubahan pada `signOut()`:**
```dart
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
```

**Perbaikan:**
- ✅ Set state ke loading saat logout
- ✅ Explicitly set state ke `null` setelah logout
- ✅ Delay untuk memastikan state propagasi

**Perubahan pada `currentUserDataProvider`:**
```dart
final currentUserDataProvider = FutureProvider.autoDispose<UserModel?>((ref) async {
  // Auto dispose agar selalu fetch fresh data
  final authService = ref.watch(authServiceProvider);
  
  // Listen ke auth state changes
  final authState = ref.watch(authStateProvider);
  
  // Jika tidak ada user, return null
  if (authState.value == null) return null;
  
  return await authService.getCurrentUserData();
});
```

**Perbaikan:**
- ✅ Tambah `.autoDispose` untuk auto cleanup
- ✅ Listen ke `authStateProvider` untuk reactive update
- ✅ Return `null` immediately jika tidak ada user

### 3. Main Screen (`lib/features/main/main_screen.dart`)

**Perubahan logout dialog:**
- ✅ Tambah loading dialog saat logout
- ✅ Force close dialog setelah logout
- ✅ Force navigate ke `/login` setelah logout
- ✅ Error handling dengan snackbar
- ✅ `barrierDismissible: false` untuk prevent tap outside

**Flow baru:**
1. User klik "Keluar"
2. Tampil dialog konfirmasi
3. User klik "Keluar" lagi
4. Tampil loading dialog "Keluar..."
5. Logout dari Firebase
6. Delay 300ms
7. Close loading dialog
8. Navigate ke `/login`

### 4. Profile Screen (`lib/features/profile/screens/profile_screen.dart`)

Implementasi logout yang sama seperti Main Screen untuk consistency.

## Cara Kerja Logout yang Baru

### Flow Lengkap:

```
User klik "Keluar"
    ↓
Tampil dialog konfirmasi
    ↓
User konfirmasi
    ↓
Tampil loading dialog
    ↓
authNotifier.signOut() dipanggil
    ├─ state = loading
    ├─ prefs.clear() ← hapus semua local data
    ├─ auth.signOut() ← logout dari Firebase
    ├─ state = null ← set user ke null
    └─ delay 200ms ← tunggu propagasi
    ↓
authStateProvider berubah
    ↓
currentUserDataProvider return null
    ↓
Router detect authState = null
    ↓
Router redirect ke /login
    ↓
Close loading dialog
    ↓
Force navigate ke /login (double ensure)
    ↓
User di halaman login (FULLY LOGGED OUT)
```

## Testing

### Test Logout Normal:
1. Login dengan akun apapun
2. Klik tombol "Keluar" di bottom nav
3. Konfirmasi logout
4. Harus muncul loading "Keluar..."
5. Harus redirect ke login dalam ~500ms
6. Coba tekan back button → tidak bisa kembali ke app
7. ✅ Session benar-benar berakhir

### Test Logout dari Profile:
1. Login dengan akun apapun
2. Buka Profil
3. Klik tombol "Keluar" merah
4. Konfirmasi logout
5. Harus sama seperti logout dari bottom nav

### Test Session Cleanup:
1. Login dengan "Remember Me" dicentang
2. Logout
3. Cek apakah email masih tersimpan → TIDAK (karena `prefs.clear()`)
4. ✅ Semua local storage ter-clear

### Test Multi-Window (Web):
1. Buka app di 2 tab browser
2. Login di tab 1
3. Logout di tab 1
4. Tab 2 otomatis logout juga (karena Firebase auth state sync)
5. ✅ Session sync across tabs

## Troubleshooting

### Jika logout masih "gantung":

1. **Check Firebase Auth:**
   ```dart
   // Di debug console, cek:
   FirebaseAuth.instance.currentUser // harus null
   ```

2. **Check Shared Preferences:**
   ```dart
   // Di debug console, cek:
   final prefs = await SharedPreferences.getInstance();
   final keys = prefs.getKeys();
   print(keys); // harus kosong atau minimal tidak ada 'rememberMe'
   ```

3. **Force Refresh:**
   - Tutup aplikasi sepenuhnya
   - Clear browser cache (untuk web)
   - Buka aplikasi lagi

4. **Nuclear Option:**
   ```dart
   // Tambahkan di signOut() jika masih ada masalah:
   await FirebaseAuth.instance.signOut();
   await FirebaseAuth.instance.signOut(); // double signout
   ```

## Benefits

✅ **Session benar-benar berakhir** - tidak gantung  
✅ **Clear semua data local** - tidak ada cache tersisa  
✅ **Force navigation** - pasti ke login  
✅ **Loading indicator** - user tahu sedang proses  
✅ **Error handling** - tidak crash jika ada error  
✅ **Consistent UX** - logout dari mana saja sama  
✅ **Auto dispose** - no memory leak  

## Catatan

- Logout sekarang memakan waktu ~500ms (termasuk delay)
- Ini normal dan diperlukan untuk memastikan state berubah
- Loading dialog membuat UX lebih baik (user tahu sedang proses)
- SharedPreferences di-clear sepenuhnya (bukan hanya auth data)
