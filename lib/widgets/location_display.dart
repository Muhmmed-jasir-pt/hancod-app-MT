import 'package:flutter/material.dart';

class LocationDisplay extends StatelessWidget {
  const LocationDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Handle location tap
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(
              '406, Skyline Park Dale, MM Road, Malappuram',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 4),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [
                Color(0xFF4CAF50), // light green
                Color(0xFF2E7D32), // darker green
              ],
            ).createShader(bounds),
            child: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 22,
              color: Colors.white, // important! lets the gradient show
            ),
          ),
        ],
      ),
    );
  }
}
