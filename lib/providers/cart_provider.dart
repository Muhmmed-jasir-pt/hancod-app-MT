// lib/providers/cart_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../providers/services_provider.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  // Add item to cart or increment quantity if exists
  void addItem(Service service) {
    final existingIndex = state.indexWhere(
      (item) => item.service.id == service.id,
    );

    if (existingIndex != -1) {
      // Item exists, increment quantity
      final updatedCart = state.map((item) {
        if (item.service.id == service.id) {
          return item.copyWith(quantity: item.quantity + 1);
        }
        return item;
      }).toList();
      state = updatedCart;
    } else {
      // New item, add to cart with quantity 1
      state = [...state, CartItem(service: service, quantity: 1)];
    }
  }

  // Remove item from cart completely
  void removeItem(String serviceId) {
    state = state.where((item) => item.service.id != serviceId).toList();
  }

  // Update specific quantity
  void updateQuantity(String serviceId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(serviceId);
      return;
    }

    final updatedCart = state.map((item) {
      if (item.service.id == serviceId) {
        return item.copyWith(quantity: newQuantity);
      }
      return item;
    }).toList();

    state = updatedCart;
  }

  // Increment quantity by 1
  void incrementQuantity(String serviceId) {
    updateQuantity(serviceId, getQuantity(serviceId) + 1);
  }

  // Decrement quantity by 1
  void decrementQuantity(String serviceId) {
    updateQuantity(serviceId, getQuantity(serviceId) - 1);
  }

  // Clear entire cart
  void clearCart() {
    state = [];
  }

  // Get quantity for a specific service
  int getQuantity(String serviceId) {
    final item = state.firstWhere(
      (item) => item.service.id == serviceId,
      orElse: () => CartItem(
        service: Service(
          id: '',
          name: '',
          category: '',
          price: 0,
          durationMinutes: 0,
          rating: 0,
          ordersCount: 0,
          imageUrl: '',
        ),
        quantity: 0,
      ),
    );
    return item.quantity;
  }

  // Check if service is in cart
  bool isInCart(String serviceId) {
    return state.any((item) => item.service.id == serviceId);
  }
}

// Main cart provider
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

// Computed provider for total items count
final cartItemsCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

// Computed provider for total price (subtotal)
final cartTotalPriceProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.totalPrice);
});

// ✅ NEW: Computed provider for final total (including taxes and discounts)
final cartFinalTotalProvider = Provider<double>((ref) {
  final subtotal = ref.watch(cartTotalPriceProvider);
  final taxes = subtotal * 0.05; // 5% tax
  final couponDiscount = 150.0; // Fixed ₹150 discount
  return subtotal + taxes - couponDiscount;
});
