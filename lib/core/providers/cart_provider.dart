import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/product_model.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addProduct(ProductModel product) {
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      // Product exists, increase quantity
      final existing = state[existingIndex];
      if (existing.quantity < product.stock) {
        state = [
          ...state.sublist(0, existingIndex),
          existing.copyWith(quantity: existing.quantity + 1),
          ...state.sublist(existingIndex + 1),
        ];
      }
    } else {
      // Add new product
      if (product.stock > 0) {
        state = [...state, CartItem(product: product, quantity: 1)];
      }
    }
  }

  void removeProduct(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void updateQuantity(String productId, int quantity) {
    final existingIndex = state.indexWhere((item) => item.product.id == productId);

    if (existingIndex >= 0) {
      final existing = state[existingIndex];
      if (quantity > 0 && quantity <= existing.product.stock) {
        state = [
          ...state.sublist(0, existingIndex),
          existing.copyWith(quantity: quantity),
          ...state.sublist(existingIndex + 1),
        ];
      } else if (quantity <= 0) {
        removeProduct(productId);
      }
    }
  }

  void increaseQuantity(String productId) {
    final existingIndex = state.indexWhere((item) => item.product.id == productId);

    if (existingIndex >= 0) {
      final existing = state[existingIndex];
      if (existing.quantity < existing.product.stock) {
        updateQuantity(productId, existing.quantity + 1);
      }
    }
  }

  void decreaseQuantity(String productId) {
    final existingIndex = state.indexWhere((item) => item.product.id == productId);

    if (existingIndex >= 0) {
      final existing = state[existingIndex];
      updateQuantity(productId, existing.quantity - 1);
    }
  }

  void clearCart() {
    state = [];
  }

  double get totalAmount {
    return state.fold<double>(0, (sum, item) => sum + item.subtotal);
  }

  int get totalItems {
    return state.fold<int>(0, (sum, item) => sum + item.quantity);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold<double>(0, (sum, item) => sum + item.subtotal);
});

final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold<int>(0, (sum, item) => sum + item.quantity);
});
