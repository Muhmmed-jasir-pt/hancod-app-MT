import 'package:flutter/material.dart';

class AvailableServices extends StatelessWidget {
  const AvailableServices({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Available Services',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),

            // Row 1
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildServiceItem('Cleaning'),
                _buildServiceItem('Waste'),
                _buildServiceItem('Plumbing'),
                _buildServiceItem('Cleaning'),
              ],
            ),

            const SizedBox(height: 16),

            // Row 2 (last includes See All)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildServiceItem('Waste'),
                _buildServiceItem('Plumbing'),
                _buildServiceItem('Cleaning'),
                _buildSeeAllItem(), // 👈 Added See All here
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceItem(String label) {
    IconData icon;
    Color iconColor;

    switch (label) {
      case 'Cleaning':
        icon = Icons.cleaning_services_rounded;
        iconColor = const Color(0xFF4FB15E);
        break;
      case 'Waste':
        icon = Icons.delete_outline_rounded;
        iconColor = Colors.orange;
        break;
      case 'Plumbing':
        icon = Icons.plumbing_rounded;
        iconColor = Colors.blue;
        break;
      default:
        icon = Icons.miscellaneous_services;
        iconColor = Colors.grey;
    }

    return SizedBox(
      width: 70,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF5F5F5),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 "See All" Circle Item
  Widget _buildSeeAllItem() {
    return SizedBox(
      width: 70,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade300, width: 1.5),
            ),
            child: const Icon(
              Icons.arrow_forward,
              color: Color(0xFF4FB15E),
              size: 28,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'See All',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF4FB15E),
            ),
          ),
        ],
      ),
    );
  }
}
