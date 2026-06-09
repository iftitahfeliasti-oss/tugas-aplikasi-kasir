# Changelog - Perbaikan Role & Alur Login

## Perubahan yang Dilakukan

### 1. Dashboard Terpisah untuk Kasir
**File Baru:** `lib/features/dashboard/screens/cashier_dashboard_screen.dart`

Dashboard khusus kasir yang fokus pada transaksi:
- ✅ Header dengan badge "KASIR"
- ✅ Stats card: Pendapatan Hari Ini & Transaksi Hari Ini
- ✅ Tombol utama: Buat Transaksi Baru
- ✅ Menu: Riwayat Struk & Profil Saya
- ✅ Daftar transaksi terakhir hari ini

### 2. Perbaikan Alur Register
**File:** `lib/features/auth/screens/register_screen.dart`

Setelah register berhasil:
- ✅ Otomatis logout
- ✅ Tampilkan pesan sukses
- ✅ Redirect ke halaman login
- ✅ User harus login manual (tidak langsung masuk dashboard)

### 3. Router dengan Role Detection
**File:** `lib/core/routes/app_router.dart`

Route `/` (home) sekarang:
- ✅ Cek role user dari Firestore
- ✅ Jika Admin → tampilkan `DashboardScreen` (dashboard lengkap)
- ✅ Jika Kasir → tampilkan `CashierDashboardScreen` (dashboard kasir)

### 4. Profile Screen Enhancement
**File:** `lib/features/profile/screens/profile_screen.dart`

Penambahan:
- ✅ Card info role dengan warna berbeda (Admin: Purple, Kasir: Blue)
- ✅ Menampilkan tipe akun & deskripsi akses
- ✅ Link ke "Debug Info Role" untuk troubleshooting

### 5. Debug & Fix Tools
**File Baru:**
- `lib/debug_role_screen.dart` - Screen untuk melihat detail role user
- `lib/fix_user_roles.dart` - Screen untuk memperbaiki role yang salah

Fitur debug:
- ✅ Tampilkan semua info user (ID, nama, email, role enum, isAdmin)
- ✅ Visual indicator role (icon & warna)
- ✅ Link ke Fix Role Screen

Fitur fix:
- ✅ Cek user yang sedang login
- ✅ Tampilkan semua user di database
- ✅ Tools untuk update role jika ada yang salah

## Cara Menggunakan

### Untuk Testing:

1. **Register sebagai Kasir:**
   - Buka aplikasi → Register
   - Pilih role "Kasir"
   - Setelah register, akan redirect ke login
   - Login dengan kredensial yang baru dibuat
   - Dashboard yang tampil adalah **Cashier Dashboard**

2. **Register sebagai Admin:**
   - Buka aplikasi → Register
   - Pilih role "Admin"
   - Setelah register, akan redirect ke login
   - Login dengan kredensial yang baru dibuat
   - Dashboard yang tampil adalah **Admin Dashboard**

3. **Debug Role:**
   - Login dengan akun manapun
   - Buka Profil → "Debug Info Role"
   - Lihat detail role user (harus sesuai dengan yang dipilih saat register)

4. **Fix Role (jika ada masalah):**
   - Buka Profil → "Debug Info Role" → "Perbaiki Role User"
   - Klik "Cek User Login Saat Ini" untuk lihat role Anda
   - Klik "Tampilkan Semua User" untuk lihat semua user di database

## Struktur Role

### Admin (role: 'admin')
- Akses penuh ke semua fitur
- Dashboard lengkap dengan:
  - Stats: Pendapatan, Transaksi, Produk, Stok Menipis
  - Quick Actions: Transaksi Baru, Kelola Produk, Laporan
  - Grafik penjualan
- Bisa akses:
  - ✅ Produk (CRUD)
  - ✅ Transaksi (view all)
  - ✅ Laporan
  - ✅ Users Management
  - ✅ Profil

### Kasir (role: 'cashier')
- Akses terbatas, fokus transaksi
- Dashboard kasir dengan:
  - Stats: Pendapatan & Transaksi Hari Ini
  - Tombol utama: Buat Transaksi Baru
  - Menu: Riwayat Struk, Profil
- Bisa akses:
  - ✅ Transaksi (create & view own)
  - ✅ Struk/Receipts
  - ✅ Profil
- Tidak bisa akses:
  - ❌ Produk (CRUD)
  - ❌ Laporan
  - ❌ Users Management

## Route Guard

File: `lib/core/routes/app_router.dart`

Route yang di-guard untuk admin only:
- `/products` - Halaman kelola produk
- `/reports` - Halaman laporan
- `/users` - Halaman kelola user

Jika kasir mencoba akses route admin → redirect ke `/` (home/dashboard kasir)

## Troubleshooting

### Masalah: User login sebagai kasir tapi muncul dashboard admin

**Solusi:**
1. Buka Profil → Debug Info Role
2. Cek field "Role (enum)" - harus `cashier` bukan `admin`
3. Cek field "Is Admin?" - harus `false`
4. Jika salah, buka "Perbaiki Role User"
5. Atau hapus akun dan register ulang

### Masalah: Setelah register langsung masuk dashboard

**Solusi:**
Sudah diperbaiki. Sekarang setelah register akan:
1. Otomatis logout
2. Tampil snackbar hijau "Registrasi berhasil! Silakan login"
3. Redirect ke halaman login

### Masalah: Bottom navigation kasir tampil menu "Produk"

**Solusi:**
Bottom nav sudah berbeda berdasarkan role:
- Admin: Beranda | Transaksi | **Produk** | Profil | Keluar
- Kasir: Beranda | Transaksi | Profil | Keluar

## File yang Diubah

1. ✅ `lib/features/dashboard/screens/cashier_dashboard_screen.dart` (BARU)
2. ✅ `lib/features/auth/screens/register_screen.dart` (DIUBAH)
3. ✅ `lib/core/routes/app_router.dart` (DIUBAH)
4. ✅ `lib/features/profile/screens/profile_screen.dart` (DIUBAH)
5. ✅ `lib/debug_role_screen.dart` (BARU)
6. ✅ `lib/fix_user_roles.dart` (BARU)

## Testing Checklist

- [ ] Register sebagai kasir → redirect ke login ✓
- [ ] Login sebagai kasir → muncul Cashier Dashboard ✓
- [ ] Kasir tidak bisa akses `/products` ✓
- [ ] Register sebagai admin → redirect ke login ✓
- [ ] Login sebagai admin → muncul Admin Dashboard ✓
- [ ] Admin bisa akses semua route ✓
- [ ] Bottom nav kasir hanya 4 menu (tanpa Produk) ✓
- [ ] Bottom nav admin 5 menu (dengan Produk) ✓
- [ ] Debug screen menampilkan role dengan benar ✓
- [ ] Profile screen menampilkan badge role yang benar ✓

## Catatan Penting

1. **Firestore Structure:**
   ```
   users/{userId}
   ├── name: string
   ├── email: string
   ├── role: "admin" | "cashier"  <- PENTING: harus lowercase
   ├── isActive: boolean
   └── createdAt: timestamp
   ```

2. **UserRole Enum:**
   ```dart
   enum UserRole {
     admin,   // untuk administrator
     cashier; // untuk kasir
   }
   ```

3. **Role Detection:**
   ```dart
   userData.isAdmin // true jika role == UserRole.admin
   userData.role.name // "admin" atau "cashier"
   userData.role.displayName // "Admin" atau "Kasir"
   ```
