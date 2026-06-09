# Pemisahan Halaman Login Kasir dan Admin

## Fitur Baru

Halaman login sekarang memiliki **tab toggle** untuk memisahkan login Kasir dan Admin dengan:
- ✅ Visual yang berbeda (warna, icon, gradient)
- ✅ Validasi role setelah login
- ✅ Error message jika login dengan form yang salah
- ✅ User experience yang lebih jelas

## Tampilan

### Login Kasir (Default)
- **Warna**: Biru (Blue - #0EA5E9)
- **Icon**: Point of Sale (🧾)
- **Gradient**: Biru muda ke biru tua
- **Button**: "Masuk sebagai Kasir"

### Login Admin
- **Warna**: Ungu (Purple - #7C3AED)
- **Icon**: Admin Panel Settings (👤🔒)
- **Gradient**: Ungu tua ke ungu muda
- **Button**: "Masuk sebagai Admin"

## Cara Kerja

### 1. Toggle Tab
User dapat beralih antara form Kasir dan Admin dengan klik tab di header:
```
┌─────────────────────────────┐
│   [Kasir] [Admin]           │
└─────────────────────────────┘
```

### 2. Validasi Role
Setelah login berhasil, sistem akan:
1. Cek role user dari Firestore
2. Bandingkan dengan tab yang dipilih
3. Jika tidak sesuai:
   - Otomatis logout
   - Tampilkan error message
   - User harus pilih tab yang benar

### 3. Flow Login

#### Login Kasir Berhasil:
```
1. User pilih tab "Kasir" (biru)
2. Masukkan email & password
3. Klik "Masuk sebagai Kasir"
4. System cek role → role = 'cashier' ✓
5. Success! → Redirect ke Cashier Dashboard
```

#### Login Admin Berhasil:
```
1. User pilih tab "Admin" (ungu)
2. Masukkan email & password
3. Klik "Masuk sebagai Admin"
4. System cek role → role = 'admin' ✓
5. Success! → Redirect ke Admin Dashboard
```

#### Login dengan Tab Salah:
```
1. User pilih tab "Admin" (ungu)
2. Masukkan email kasir & password
3. Klik "Masuk sebagai Admin"
4. System cek role → role = 'cashier' ✗
5. Otomatis logout
6. Error: "Akun ini bukan akun Admin. 
   Silakan gunakan form login Kasir."
7. User harus ganti ke tab "Kasir"
```

## Perubahan Kode

### File: `lib/features/auth/screens/login_screen.dart`

#### 1. Import UserRole
```dart
import '../../../core/models/user_model.dart';
```

#### 2. State untuk Toggle
```dart
UserRole _selectedLoginType = UserRole.cashier; // Default kasir
```

#### 3. Warna Dinamis
```dart
final primaryColor = _selectedLoginType == UserRole.admin
    ? const Color(0xFF7C3AED) // Purple
    : const Color(0xFF0EA5E9); // Blue

final gradientColors = _selectedLoginType == UserRole.admin
    ? [const Color(0xFF7C3AED), const Color(0xFF9333EA)]
    : [const Color(0xFF0284C7), const Color(0xFF0EA5E9)];
```

#### 4. Validasi Role di _handleLogin()
```dart
// Setelah login berhasil
final userData = await ref.read(currentUserDataProvider.future);

if (userData != null && userData.role != _selectedLoginType) {
  // Role tidak sesuai
  await ref.read(authNotifierProvider.notifier).signOut();
  
  setState(() {
    _errorMessage = _selectedLoginType == UserRole.admin
        ? 'Akun ini bukan akun Admin. Gunakan form Kasir.'
        : 'Akun ini bukan akun Kasir. Gunakan form Admin.';
  });
  return;
}
```

#### 5. Tab Button Widget
Widget baru `_TabButton` untuk toggle antara Kasir dan Admin dengan animasi.

## Error Messages

### Kasir Login di Form Admin:
> "Akun ini bukan akun Admin. Silakan gunakan form login Kasir."

### Admin Login di Form Kasir:
> "Akun ini bukan akun Kasir. Silakan gunakan form login Admin."

## Testing

### Test Case 1: Login Kasir Normal
1. Pilih tab "Kasir" (biru)
2. Login dengan akun kasir
3. ✅ Berhasil masuk → Cashier Dashboard

### Test Case 2: Login Admin Normal
1. Pilih tab "Admin" (ungu)
2. Login dengan akun admin
3. ✅ Berhasil masuk → Admin Dashboard

### Test Case 3: Kasir Login di Form Admin (ERROR)
1. Pilih tab "Admin" (ungu)
2. Login dengan akun kasir
3. ❌ Error muncul
4. Ganti tab ke "Kasir" (biru)
5. Login lagi
6. ✅ Berhasil masuk → Cashier Dashboard

### Test Case 4: Admin Login di Form Kasir (ERROR)
1. Pilih tab "Kasir" (biru)
2. Login dengan akun admin
3. ❌ Error muncul
4. Ganti tab ke "Admin" (ungu)
5. Login lagi
6. ✅ Berhasil masuk → Admin Dashboard

### Test Case 5: Toggle Tab
1. Buka halaman login
2. Default: Tab "Kasir" (biru)
3. Klik tab "Admin"
4. ✅ Warna berubah jadi ungu
5. ✅ Icon berubah jadi admin icon
6. ✅ Button text berubah jadi "Masuk sebagai Admin"
7. Klik tab "Kasir"
8. ✅ Kembali ke tampilan biru

## UI Components

### Tab Button States

**Tidak Aktif (Kasir):**
```
┌──────────────┐
│ 🧾 Kasir     │  ← putih transparan, text putih 70%
└──────────────┘
```

**Aktif (Kasir):**
```
┌──────────────┐
│ 🧾 Kasir     │  ← background putih, text biru, shadow
└──────────────┘
```

**Tidak Aktif (Admin):**
```
┌──────────────┐
│ 👤🔒 Admin   │  ← putih transparan, text putih 70%
└──────────────┘
```

**Aktif (Admin):**
```
┌──────────────┐
│ 👤🔒 Admin   │  ← background putih, text ungu, shadow
└──────────────┘
```

### Animasi
- Transisi warna: 200ms
- Fade in/out error message
- Shadow muncul saat tab aktif

## Keuntungan

1. **Clarity**: User tahu login sebagai apa
2. **Security**: Validasi role mencegah akses salah
3. **UX**: Visual feedback yang jelas (warna berbeda)
4. **Error Prevention**: User dipaksa pilih role yang benar
5. **Modern**: Toggle tab lebih intuitif daripada dropdown

## Troubleshooting

### Q: Error "Akun bukan Admin" padahal akun admin
**A**: Cek data di Firestore → field `role` harus `'admin'` (lowercase)

### Q: Warna tidak berubah saat toggle tab
**A**: Clear cache browser atau restart app

### Q: Setelah error, login tidak berhasil
**A**: 
1. Pastikan pilih tab yang benar (sesuai role akun)
2. Refresh halaman jika perlu
3. Gunakan Debug Role screen untuk verifikasi

### Q: Tab default selalu Kasir, bagaimana ubah ke Admin?
**A**: Ini by design. User harus manual pilih tab Admin. Atau bisa ubah:
```dart
UserRole _selectedLoginType = UserRole.admin; // ubah default
```

## File Backup

File backup tersimpan di:
```
lib/features/auth/screens/login_screen_backup.dart
```

Jika ada masalah, bisa restore:
```bash
cd c:\webproject\aplikasi_kasir
copy lib\features\auth\screens\login_screen_backup.dart lib\features\auth\screens\login_screen.dart
```

## Next Steps

Fitur yang bisa ditambahkan:
- [ ] Remember last selected tab (SharedPreferences)
- [ ] Animasi transisi gradient saat toggle
- [ ] Deep link untuk langsung ke tab admin/kasir
- [ ] Fingerprint/biometric login
- [ ] QR code login untuk kasir
