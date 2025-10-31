import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/cart_provider.dart';

class BillDetails extends ConsumerWidget {
  const BillDetails({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final totalPrice = ref.watch(cartTotalPriceProvider);

    final double subtotal = totalPrice;
    final double taxes = subtotal * 0.05;
    final double couponDiscount = 150.0;
    final double finalTotal = subtotal + taxes - couponDiscount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // ✅ Main white box
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // Bill rows
              ...cartItems.map(
                (cartItem) => _BillRow(
                  title: cartItem.service.name,
                  value: '₹${cartItem.totalPrice.toStringAsFixed(0)}',
                ),
              ),
              _BillRow(
                title: 'Taxes and Fees',
                value: '₹${taxes.toStringAsFixed(0)}',
              ),
              if (couponDiscount > 0)
                _BillRow(
                  title: 'Coupon Code',
                  value: '-₹${couponDiscount.toStringAsFixed(0)}',
                  valueColor: Colors.green,
                  showIcon: true,
                ),

              // ✅ Dotted line
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: CustomPaint(
                  painter: DottedLinePainter(),
                  size: const Size(double.infinity, 1),
                ),
              ),

              // ✅ Total Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    '₹${finalTotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ✅ "Bill Details" label exactly coincides with top-left corner
        Positioned(
          top: 0, // 👈 aligns exactly with the top edge of the white box
          left: 0, // 👈 already perfect
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 224, 224, 224),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                bottomRight: Radius.circular(8),
              ),
            ),
            child: const Text(
              'Bill Details',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ✅ Dotted line painter
class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 1.0;

    const double dashWidth = 4.0;
    const double dashSpace = 3.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// ✅ Bill Row widget
class _BillRow extends StatelessWidget {
  final String title;
  final String value;
  final Color? valueColor;
  final bool showIcon;

  const _BillRow({
    required this.title,
    required this.value,
    this.valueColor,
    this.showIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, color: Colors.black87),
          ),
          Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: valueColor ?? Colors.black87,
                ),
              ),
              if (showIcon)
                const Padding(
                  padding: EdgeInsets.only(left: 4.0),
                  child: Icon(Icons.close, color: Colors.green, size: 16),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
