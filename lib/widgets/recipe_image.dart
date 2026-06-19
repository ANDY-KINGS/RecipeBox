import 'package:flutter/material.dart';

class RecipeImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadiusGeometry? borderRadius;

  const RecipeImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: url.startsWith('http')
          ? Image.network(
              url,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (_, _, _) => Container(
                width: width,
                height: height,
                color: Colors.grey.shade300,
                child: const Icon(Icons.restaurant, color: Colors.grey, size: 32),
              ),
            )
          : Image.asset(
              url,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (_, _, _) => Container(
                width: width,
                height: height,
                color: Colors.grey.shade300,
                child: const Icon(Icons.restaurant, color: Colors.grey, size: 32),
              ),
            ),
    );
  }
}