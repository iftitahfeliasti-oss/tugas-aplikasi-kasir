import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get all products
  Stream<List<ProductModel>> getProducts() {
    return _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList());
  }

  // Get products by category
  Stream<List<ProductModel>> getProductsByCategory(String category) {
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList());
  }

  // Search products
  Stream<List<ProductModel>> searchProducts(String query) {
    return _firestore.collection('products').snapshots().map((snapshot) =>
        snapshot.docs
            .map((doc) => ProductModel.fromFirestore(doc))
            .where((product) =>
                product.name.toLowerCase().contains(query.toLowerCase()))
            .toList());
  }

  // Get product by ID
  Future<ProductModel?> getProductById(String id) async {
    final doc = await _firestore.collection('products').doc(id).get();
    if (!doc.exists) return null;
    return ProductModel.fromFirestore(doc);
  }

  // Add product — imageFile pakai XFile agar support Web & Mobile
  Future<String> addProduct(ProductModel product, {XFile? imageFile}) async {
    String? imageUrl;
    if (imageFile != null) {
      imageUrl = await _uploadImage(imageFile);
    }

    final docRef = await _firestore.collection('products').add({
      'name': product.name,
      'category': product.category,
      'price': product.price,
      'stock': product.stock,
      'description': product.description,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return docRef.id;
  }

  // Update product
  Future<void> updateProduct(
    String id,
    ProductModel product, {
    XFile? imageFile,
  }) async {
    String? imageUrl = product.imageUrl;

    if (imageFile != null) {
      if (product.imageUrl != null) {
        await _deleteImage(product.imageUrl!);
      }
      imageUrl = await _uploadImage(imageFile);
    }

    await _firestore.collection('products').doc(id).update({
      'name': product.name,
      'category': product.category,
      'price': product.price,
      'stock': product.stock,
      'description': product.description,
      'imageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete product
  Future<void> deleteProduct(String id) async {
    final product = await getProductById(id);
    if (product?.imageUrl != null) {
      await _deleteImage(product!.imageUrl!);
    }
    await _firestore.collection('products').doc(id).delete();
  }

  // Update stock
  Future<void> updateStock(String id, int newStock) async {
    await _firestore.collection('products').doc(id).update({
      'stock': newStock,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Reduce stock after purchase
  Future<void> reduceStock(String productId, int quantity) async {
    final product = await getProductById(productId);
    if (product != null) {
      final newStock = product.stock - quantity;
      await updateStock(productId, newStock);
    }
  }

  // Get low stock products
  Stream<List<ProductModel>> getLowStockProducts() {
    return _firestore
        .collection('products')
        .where('stock', isLessThanOrEqualTo: 10)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ProductModel.fromFirestore(doc)).toList());
  }

  // Upload image — pakai XFile.readAsBytes() agar support Web & Mobile
  Future<String> _uploadImage(XFile imageFile) async {
    final fileName = DateTime.now().millisecondsSinceEpoch.toString();
    final ref = _storage.ref().child('products/$fileName');
    final bytes = await imageFile.readAsBytes();
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    return await ref.getDownloadURL();
  }

  // Delete image from Firebase Storage
  Future<void> _deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      // Image already deleted or doesn't exist
    }
  }
}
