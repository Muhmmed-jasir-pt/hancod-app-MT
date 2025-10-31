// lib/widgets/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_guard.dart';
import 'bottom_nav_bar.dart';
import 'location_display.dart';
import 'photo_banner.dart';
import 'available_services.dart';
import 'specific_service.dart';
import 'my_account_screen.dart';
import 'search_widget.dart'; // ✅ Import Search Widget
import 'my_cart_screen.dart'; // ✅ Import Cart Screen
import '../providers/cart_provider.dart'; // ✅ Import Cart Provider

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  // ✅ Updated pages to use the actual MyAccountScreen
  final List<Widget> _pages = [
    const HomeContent(),
    const BookingsPage(),
    const MyAccountScreen(), // ✅ Now using the full account screen
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        body: _pages[_currentIndex],
        bottomNavigationBar: BottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
        ),
      ),
    );
  }
}

// ✅ Home Content (with Search Bar and Cart Badge)
class HomeContent extends ConsumerWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ Watch cart items count provider for the badge
    final cartItemsCount = ref.watch(cartItemsCountProvider);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(top: 75.0, left: 15.0, right: 15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: LocationDisplay()),
                const SizedBox(width: 16),
                // ✅ Cart Icon with Badge
                Stack(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: ShaderMask(
                          shaderCallback: (Rect bounds) {
                            return const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 118, 242, 124),
                                Color.fromARGB(255, 3, 78, 7),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ).createShader(bounds);
                          },
                          child: const Icon(
                            Icons.shopping_cart,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        onPressed: () {
                          // ✅ Navigate to Cart Screen when cart icon is pressed
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const MyCartScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    // ✅ Cart Badge (like WhatsApp notification)
                    if (cartItemsCount > 0)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            cartItemsCount > 99
                                ? '99+'
                                : cartItemsCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              height: 1.0,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            const PhotoBanner(
              height: 150,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),

            const SizedBox(height: 16),

            // ✅ Search Widget placed right after Photo Banner
            const SearchBarWidget(),

            const SizedBox(height: 16),

            const AvailableServices(),

            const SizedBox(height: 20),

            const SpecificServiceSection(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ✅ Bookings Page
class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "My Bookings",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 64,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No bookings yet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Your upcoming appointments will appear here',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
