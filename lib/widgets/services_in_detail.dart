import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'cleaning_tabs.dart';
import 'service_card.dart';
import '../providers/services_provider.dart';
import 'cart_bottom_bar.dart';

class ServicesInDetailScreen extends ConsumerStatefulWidget {
  const ServicesInDetailScreen({super.key});

  @override
  ConsumerState<ServicesInDetailScreen> createState() =>
      _ServicesInDetailScreenState();
}

class _ServicesInDetailScreenState extends ConsumerState<ServicesInDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // ⚡ Faster animation controller (was 600ms → now 400ms)
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    // 🎢 Smooth slide from left with lighter offset
    _slideAnimation =
        Tween<Offset>(
          begin: const Offset(-0.10, 0), // smaller offset for softer entry
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutExpo, // smoother, more natural feel
          ),
        );

    // ✅ Fade in smoothly
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    // Short delay for first frame stabilization
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = ref.watch(servicesProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 233, 233, 233),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_rounded,
                size: 18,
                color: Colors.black87,
              ),
              onPressed: () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
        title: const Padding(
          padding: EdgeInsets.only(left: 8.0),
          child: Text(
            'Cleaning Services',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 16.0),
                    child: CleaningTabs(),
                  ),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 90),
                          itemCount: services.length,
                          itemBuilder: (context, index) {
                            final service = services[index];
                            // ✅ Staggered entry (quicker now)
                            final delay = (index * 0.04).clamp(0.0, 0.3);
                            final value = (_controller.value - delay)
                                .clamp(0.0, 1.0)
                                .toDouble();
                            final curved = Curves.easeOutExpo.transform(value);

                            return Transform.translate(
                              offset: Offset(-30 * (1 - curved), 0),
                              child: Opacity(
                                opacity: curved,
                                child: ServiceCard(service: service),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ✅ Floating cart bar
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CartBottomBar(),
          ),
        ],
      ),
    );
  }
}
