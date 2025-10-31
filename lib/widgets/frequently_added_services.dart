import 'package:flutter/material.dart';

class FrequentlyAddedServices extends StatelessWidget {
  const FrequentlyAddedServices({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Title ---
        const Padding(
          padding: EdgeInsets.only(
            left: 0.0,
            bottom: 12.0,
          ), // ✅ Matches 20px parent padding
          child: Text(
            'Frequently added services',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),

        // --- Horizontal List of Cards ---
        SizedBox(
          height: 210,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(
              left: 0,
              right: 20,
            ), // ✅ Right padding only
            itemCount: 5, // Increased sample count
            itemBuilder: (context, index) {
              // Sample services data
              final services = [
                {
                  'name': 'Toilet Cleaning',
                  'price': '₹500',
                  'image':
                      'https://firebasestorage.googleapis.com/v0/b/hancod-task.firebasestorage.app/o/services_images%2Fistockphoto-153187215-612x612.jpg?alt=media&token=df959276-0382-4fa6-8ae4-81e97f2fd32b',
                },
                {
                  'name': 'Kitchen Cleaning',
                  'price': '₹600',
                  'image':
                      'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136',
                },
                {
                  'name': 'Fan Cleaning',
                  'price': '₹300',
                  'image':
                      'https://images.unsplash.com/photo-1581578731548-c64695cc6952',
                },
                {
                  'name': 'Sofa Cleaning',
                  'price': '₹700',
                  'image':
                      'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92',
                },
                {
                  'name': 'Carpet Cleaning',
                  'price': '₹800',
                  'image':
                      'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92',
                },
              ];

              final service = services[index % services.length];

              return Container(
                width: 150,
                margin: EdgeInsets.only(
                  left: index == 0
                      ? 0
                      : 8, // ✅ First item starts at 20px from left edge
                  right: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Service Image ---
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: Image.network(
                        service['image']!,
                        height: 110,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 110,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported_rounded),
                        ),
                      ),
                    ),

                    // --- Service Title ---
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 10,
                        right: 10,
                        top: 8,
                      ),
                      child: Text(
                        service['name']!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // --- Price and Add Button ---
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            service['price']!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          // ✅ Gradient + Button
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF4FB15E), Color(0xFF2E7D32)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.green[800]!.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
