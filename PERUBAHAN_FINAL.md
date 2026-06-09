# Perubahan Final - Aplikasi Kasir

## 1. ✅ Login Simplifikasi (SELESAI)

### Perubahan:
- ❌ Hapus tab toggle Kasir/Admin
- ✅ Login satu form untuk semua
- ✅ Auto detect role dari Firestore
- ✅ Redirect otomatis:
  - Kasir → Cashier Dashboard
  - Admin → Admin Dashboard

### Cara Kerja:
```
User login dengan email & password
    ↓
Firebase Auth
    ↓
Ambil data user dari Firestore
    ↓
Cek role field
    ↓
    ├─ role = 'cashier' → Cashier Dashboard
    └─ role = 'admin' → Admin Dashboard
```

## 2. ⏳ Halaman Transaksi Kasir (NEXT)

### Flow Transaksi Kasir:
```
1. Pilih Produk
   ├─ List produk dengan search
   ├─ Category filter
   ├─ Klik produk → tambah ke keranjang
   └─ Atur quantity

2. Keranjang Belanja
   ├─ List item di keranjang
   ├─ Edit quantity per item
   ├─ Hapus item
   ├─ Total harga realtime
   └─ Button "Bayar"

3. Pembayaran
   ├─ Review total belanja
   ├─ Input uang tunai
   ├─ Hitung kembalian otomatis
   ├─ Button "Proses Pembayaran"
   └─ Simpan ke Firestore

4. Struk
   ├─ Tampil struk transaksi
   ├─ Print/Download PDF
   ├─ Button "Transaksi Baru"
   └─ Kembali ke step 1
```

### UI Layout:
```
┌─────────────────────────────────────┐
│  KASIR - TRANSAKSI BARU             │
├──────────────┬──────────────────────┤
│              │                      │
│  PRODUK      │   KERANJANG          │
│              │                      │
│  [Search]    │   Item 1  Rp10,000   │
│              │   Item 2  Rp20,000   │
│  • Produk A  │   ─────────────────  │
│  • Produk B  │   Total:  Rp30,000   │
│  • Produk C  │                      │
│              │   [BAYAR]            │
│              │                      │
└──────────────┴──────────────────────┘
```

## 3. ⏳ Halaman Transaksi Admin (NEXT)

### Fitur:
- ✅ Tampilkan history semua transaksi
- ✅ Filter by date range
- ✅ Filter by kasir
- ✅ Search by transaction ID
- ✅ View detail transaksi
- ✅ Export to Excel/PDF
- ❌ TIDAK BISA buat transaksi baru

### UI Layout:
```
┌─────────────────────────────────────┐
│  ADMIN - HISTORY TRANSAKSI          │
├─────────────────────────────────────┤
│  [Filter] [Search] [Export]         │
├─────────────────────────────────────┤
│  Date       | Kasir  | Total        │
│  ────────────────────────────────── │
│  01/01/2024 | Budi   | Rp 100,000   │
│  01/01/2024 | Ani    | Rp 150,000   │
│  01/01/2024 | Budi   | Rp 200,000   │
└─────────────────────────────────────┘
```

## 4. ⏳ Fix Overflow Issues (NEXT)

### Area yang sering overflow:
- [ ] Dashboard stats cards
- [ ] Product list
- [ ] Transaction list
- [ ] Profile screen
- [ ] Forms (register, login)

### Solusi:
```dart
// Wrap dengan Flexible/Expanded
Flexible(
  child: Text('...', overflow: TextOverflow.ellipsis)
)

// SingleChildScrollView untuk long content
SingleChildScrollView(
  child: Column(...)
)

// ListView.builder untuk list
ListView.builder(
  shrinkWrap: true,
  physics: NeverScrollableScrollPhysics(),
)
```

## Files to Create/Modify

### Create:
1. `lib/features/transactions/screens/cashier_transaction_screen.dart`
   - Full flow transaksi kasir
   - Product picker
   - Cart management
   - Payment process

2. `lib/features/transactions/screens/admin_transaction_history_screen.dart`
   - History transaksi
   - Filters & search
   - Export functionality

### Modify:
1. `lib/core/routes/app_router.dart`
   - Route `/transactions` → cek role
   - Kasir → CashierTransactionScreen
   - Admin → AdminTransactionHistoryScreen

2. All screens with overflow
   - Add Flexible/Expanded
   - Add overflow handling
   - Test responsive

## Implementation Order

1. ✅ **Login Simplifikasi** (DONE)
2. 🔄 **Cashier Transaction Flow** (IN PROGRESS)
   - Create CashierTransactionScreen
   - Product picker with search
   - Cart state management
   - Payment dialog
   - Receipt generation
3. ⏳ **Admin Transaction History** (TODO)
   - Create AdminTransactionHistoryScreen
   - List all transactions
   - Filters & search
4. ⏳ **Fix Overflow** (TODO)
   - Scan all screens
   - Add Flexible/Expanded
   - Test on different screen sizes

## Testing Checklist

### Login:
- [ ] Login sebagai kasir → Cashier Dashboard
- [ ] Login sebagai admin → Admin Dashboard
- [ ] No tab toggle visible
- [ ] Success message shows correct role

### Transaksi Kasir:
- [ ] Bisa pilih produk
- [ ] Produk masuk keranjang
- [ ] Bisa edit quantity
- [ ] Bisa hapus item
- [ ] Total hitung otomatis
- [ ] Input uang tunai
- [ ] Kembalian hitung otomatis
- [ ] Simpan ke Firestore
- [ ] Struk tampil
- [ ] Bisa transaksi baru

### Transaksi Admin:
- [ ] Tampil history transaksi
- [ ] Filter by date works
- [ ] Search works
- [ ] View detail works
- [ ] Export works
- [ ] TIDAK ada button "Transaksi Baru"

### Overflow:
- [ ] No overflow di Dashboard
- [ ] No overflow di Products
- [ ] No overflow di Transactions
- [ ] No overflow di Profile
- [ ] Text truncate dengan ellipsis
- [ ] Scroll works di semua screen
