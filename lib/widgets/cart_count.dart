import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';

class CartCount extends ConsumerWidget {
  final List<CartItem> cartItems;

  const CartCount({super.key, required this.cartItems});

  Widget _buildItemRow({
    required int index,
    required String title,
    required int quantity,
    required String priceText,
    required String serviceId,
    required WidgetRef ref,
  }) {
    // Small reusable box for +, -, and count
    Widget box(Widget child, {Color? color, BorderRadius? radius}) {
      return Container(
        width: 32,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color ?? const Color(0xFF616161),
          borderRadius: radius ?? BorderRadius.zero,
        ),
        child: child,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          // Index + title
          Expanded(
            child: Row(
              children: [
                Text(
                  '$index.',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Counter group
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // minus button — left corners curved
              GestureDetector(
                onTap: () {
                  ref.read(cartProvider.notifier).decrementQuantity(serviceId);
                },
                child: box(
                  const Icon(Icons.remove, size: 16, color: Colors.white),
                  color: const Color(0xFF616161),
                  radius: const BorderRadius.only(
                    topLeft: Radius.circular(5),
                    bottomLeft: Radius.circular(5),
                  ),
                ),
              ),

              // quantity box (flat)
              Container(
                width: 36,
                height: 28,
                alignment: Alignment.center,
                color: const Color(0xFFEEEEEE),
                child: Text(
                  quantity.toString(),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF333333),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // plus button — right corners curved
              GestureDetector(
                onTap: () {
                  ref.read(cartProvider.notifier).incrementQuantity(serviceId);
                },
                child: box(
                  const Icon(Icons.add, size: 16, color: Colors.white),
                  color: const Color(0xFF616161),
                  radius: const BorderRadius.only(
                    topRight: Radius.circular(5),
                    bottomRight: Radius.circular(5),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(width: 12),

          // Price aligned right
          SizedBox(
            width: 76,
            child: Text(
              priceText,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF333333),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...cartItems.asMap().entries.map((entry) {
          final index = entry.key + 1;
          final cartItem = entry.value;

          return _buildItemRow(
            index: index,
            title: cartItem.service.name,
            quantity: cartItem.quantity,
            priceText: '₹${cartItem.totalPrice.toStringAsFixed(0)}',
            serviceId: cartItem.service.id,
            ref: ref,
          );
        }),
      ],
    );
  }
}
