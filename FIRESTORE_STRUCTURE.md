# Firestore Database Structure

## Collections

### users
Stores user account information

```
users/{userId}
├── id: string (document ID)
├── name: string
├── email: string
├── role: string (enum: 'admin', 'cashier')
├── isActive: boolean
└── createdAt: timestamp
```

**Indexes:**
- role (ascending)
- createdAt (descending)

---

### products
Stores product inventory

```
products/{productId}
├── id: string (document ID)
├── name: string
├── category: string
├── price: number (double)
├── stock: number (integer)
├── description: string
├── imageUrl: string (nullable)
├── createdAt: timestamp
└── updatedAt: timestamp
```

**Indexes:**
- category (ascending), createdAt (descending)
- stock (ascending) - for low stock queries
- name (ascending) - for search

---

### transactions
Stores completed transactions

```
transactions/{transactionId}
├── id: string (document ID)
├── cashierId: string (references users/{userId})
├── cashierName: string
├── totalAmount: number (double)
├── cashPaid: number (double)
├── changeAmount: number (double)
└── createdAt: timestamp
```

**Indexes:**
- cashierId (ascending), createdAt (descending)
- createdAt (descending)

---

### transaction_items
Stores individual items within each transaction

```
transaction_items/{itemId}
├── id: string (document ID)
├── transactionId: string (references transactions/{transactionId})
├── productId: string (references products/{productId})
├── productName: string
├── quantity: number (integer)
├── price: number (double) - price at time of purchase
└── subtotal: number (double) - quantity * price
```

**Indexes:**
- transactionId (ascending)
- productId (ascending)

---

## Sample Data

### Sample User (Admin)
```json
{
  "name": "Admin User",
  "email": "admin@pos.com",
  "role": "admin",
  "isActive": true,
  "createdAt": "2024-01-15T10:00:00Z"
}
```

### Sample User (Cashier)
```json
{
  "name": "John Doe",
  "email": "john@pos.com",
  "role": "cashier",
  "isActive": true,
  "createdAt": "2024-01-15T10:30:00Z"
}
```

### Sample Product
```json
{
  "name": "Coca Cola 330ml",
  "category": "Beverages",
  "price": 1.50,
  "stock": 150,
  "description": "Refreshing cola drink",
  "imageUrl": "https://storage.googleapis.com/...",
  "createdAt": "2024-01-15T09:00:00Z",
  "updatedAt": "2024-01-15T09:00:00Z"
}
```

### Sample Transaction
```json
{
  "cashierId": "abc123def456",
  "cashierName": "John Doe",
  "totalAmount": 15.50,
  "cashPaid": 20.00,
  "changeAmount": 4.50,
  "createdAt": "2024-01-15T14:30:00Z"
}
```

### Sample Transaction Item
```json
{
  "transactionId": "xyz789ghi012",
  "productId": "prod123abc456",
  "productName": "Coca Cola 330ml",
  "quantity": 10,
  "price": 1.50,
  "subtotal": 15.00
}
```

---

## Query Examples

### Get all active users
```dart
FirebaseFirestore.instance
  .collection('users')
  .where('isActive', isEqualTo: true)
  .get();
```

### Get products by category
```dart
FirebaseFirestore.instance
  .collection('products')
  .where('category', isEqualTo: 'Beverages')
  .orderBy('name')
  .get();
```

### Get low stock products
```dart
FirebaseFirestore.instance
  .collection('products')
  .where('stock', isLessThanOrEqualTo: 10)
  .get();
```

### Get today's transactions
```dart
final startOfDay = DateTime(now.year, now.month, now.day);
FirebaseFirestore.instance
  .collection('transactions')
  .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
  .orderBy('createdAt', descending: true)
  .get();
```

### Get transaction with items
```dart
// First get transaction
final transaction = await FirebaseFirestore.instance
  .collection('transactions')
  .doc(transactionId)
  .get();

// Then get items
final items = await FirebaseFirestore.instance
  .collection('transaction_items')
  .where('transactionId', isEqualTo: transactionId)
  .get();
```

---

## Performance Optimization

### Composite Indexes
Create these composite indexes in Firebase Console:

1. **products**: category (Ascending), createdAt (Descending)
2. **transactions**: cashierId (Ascending), createdAt (Descending)
3. **transactions**: createdAt (Descending)
4. **transaction_items**: transactionId (Ascending)

### Data Denormalization
- Store `cashierName` in transactions (denormalized from users)
- Store `productName` and `price` in transaction_items (snapshot at purchase time)

This prevents the need for joins and preserves historical data even if products/users are updated or deleted.

---

## Backup Strategy

1. Enable Firestore automatic backups
2. Export data weekly
3. Store backups in Google Cloud Storage
4. Test restore procedures regularly
