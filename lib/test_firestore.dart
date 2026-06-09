import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> testFirestore() async {
  await FirebaseFirestore.instance.collection('products').add({
    'nama': 'Produk Test',
    'harga': 10000,
    'stok': 10,
    'createdAt': FieldValue.serverTimestamp(),
  });
}