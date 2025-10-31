import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cart_provider.dart';
import '../widgets/my_cart_screen.dart';

class CartBottomBar extends ConsumerWidget {
  const CartBottomBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalItems = ref.watch(cartItemsCountProvider);
    final totalPrice = ref.watch(cartTotalPriceProvider);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 24), // ✅ adjusted margins
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: Text(
                totalItems > 0
                    ? '$totalItems ${totalItems == 1 ? 'item' : 'items'}  |  ₹${totalPrice.toStringAsFixed(0)}'
                    : 'items  |  ₹',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ),
            GestureDetector(
              onTap: totalItems > 0
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const MyCartScreen(),
                        ),
                      );
                    }
                  : null,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: totalItems > 0
                      ? const Color(0xFFFF7043)
                      : Colors.grey[400],
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(18),
                    top: Radius.circular(18),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 20,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Text(
                      'VIEW CART',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        letterSpacing: 0.5,
                      ),
                    ),
                    if (totalItems > 0)
                      const Positioned(
                        right: 0,
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                          size: 20,
                          weight: 900,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
