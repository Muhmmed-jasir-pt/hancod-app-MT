import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/services_provider.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';

class ServiceCard extends ConsumerStatefulWidget {
  final Service service;

  const ServiceCard({super.key, required this.service});

  @override
  ConsumerState<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends ConsumerState<ServiceCard> {
  @override
  Widget build(BuildContext context) {
    // Watch the cart to get current quantity for this service
    final quantity = ref.watch(
      cartProvider.select(
        (cartItems) => cartItems
            .firstWhere(
              (item) => item.service.id == widget.service.id,
              orElse: () => CartItem(service: widget.service, quantity: 0),
            )
            .quantity,
      ),
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Main content
          Row(
            children: [
              // ✅ Image with left margin and all corners curved
              Padding(
                padding: const EdgeInsets.only(
                  left: 15, // ✅ Left margin same as top/bottom
                  top: 8, // ✅ Top margin
                  bottom: 8, // ✅ Bottom margin
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    12,
                  ), // ✅ All corners curved
                  child: SizedBox(
                    width: 110,
                    height: 110,
                    child: Image.network(
                      widget.service.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported_rounded),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star, color: Color(0xFFFFC107), size: 16),
                          SizedBox(width: 4),
                          Text(
                            '(${widget.service.rating}/5) ${widget.service.ordersCount} Orders',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        widget.service.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${widget.service.durationMinutes} Minutes',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '₹ ${widget.service.price}',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ✅ Add / Quantity button bottom-right
          Positioned(
            bottom: 0,
            right: 0,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                height: 40,
                width: 120,
                decoration: BoxDecoration(
                  gradient: quantity == 0
                      ? const LinearGradient(
                          colors: [Color(0xFF57C685), Color(0xFF19985D)],
                          begin: Alignment.bottomLeft,
                          end: Alignment.bottomRight,
                        )
                      : const LinearGradient(
                          colors: [Color(0xFFE8F6EF), Color(0xFFDDF4E6)],
                          begin: Alignment.bottomLeft,
                          end: Alignment.bottomRight,
                        ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: quantity == 0
                      ? InkWell(
                          key: const ValueKey('add'),
                          onTap: () {
                            // Add to cart using Riverpod
                            ref
                                .read(cartProvider.notifier)
                                .addItem(widget.service);
                          },
                          child: const Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Add',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.add, color: Colors.white, size: 18),
                              ],
                            ),
                          ),
                        )
                      : Row(
                          key: const ValueKey('counter'),
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.remove,
                                color: Color(0xFF19985D),
                              ),
                              onPressed: () {
                                // Decrement quantity using Riverpod
                                ref
                                    .read(cartProvider.notifier)
                                    .decrementQuantity(widget.service.id);
                              },
                            ),
                            Text(
                              '$quantity',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                            IconButton(
                              padding: EdgeInsets.zero,
                              icon: const Icon(
                                Icons.add,
                                color: Color(0xFF19985D),
                              ),
                              onPressed: () {
                                // Increment quantity using Riverpod
                                ref
                                    .read(cartProvider.notifier)
                                    .incrementQuantity(widget.service.id);
                              },
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
