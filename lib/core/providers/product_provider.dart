import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/product_service.dart';
import '../models/product_model.dart';

final productServiceProvider = Provider<ProductService>((ref) => ProductService());

final productsProvider = StreamProvider<List<ProductModel>>((ref) {
  return ref.watch(productServiceProvider).getProducts();
});

final productsByCategoryProvider = StreamProvider.family<List<ProductModel>, String>((ref, category) {
  return ref.watch(productServiceProvider).getProductsByCategory(category);
});

final searchProductsProvider = StreamProvider.family<List<ProductModel>, String>((ref, query) {
  if (query.isEmpty) {
    return ref.watch(productServiceProvider).getProducts();
  }
  return ref.watch(productServiceProvider).searchProducts(query);
});

final lowStockProductsProvider = StreamProvider<List<ProductModel>>((ref) {
  return ref.watch(productServiceProvider).getLowStockProducts();
});

final productByIdProvider = FutureProvider.family<ProductModel?, String>((ref, id) async {
  return await ref.watch(productServiceProvider).getProductById(id);
});

final selectedCategoryProvider = StateProvider<String?>((ref) => null);
