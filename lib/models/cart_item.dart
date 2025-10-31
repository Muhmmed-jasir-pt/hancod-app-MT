// lib/models/cart_item.dart
import '../providers/services_provider.dart';

class CartItem {
  final Service service;
  int quantity;

  CartItem({required this.service, required this.quantity});

  double get totalPrice => service.price * quantity;

  CartItem copyWith({Service? service, int? quantity}) {
    return CartItem(
      service: service ?? this.service,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && other.service.id == service.id;
  }

  @override
  int get hashCode => service.id.hashCode;
}
