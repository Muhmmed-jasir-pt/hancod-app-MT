import 'package:flutter/material.dart';

class PhotoBanner extends StatelessWidget {
  final double height;
  final BorderRadiusGeometry borderRadius;
  final BoxFit fit;

  const PhotoBanner({
    super.key,
    this.height = 200,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        image: const DecorationImage(
          image: AssetImage('assets/images/service_banner.png'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
