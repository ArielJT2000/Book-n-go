import 'package:flutter/material.dart';
import 'package:book_n_go/core/theme/app_colors.dart';

/// Foto de paquete: archivo local o imagen de red.
class PackagePhoto extends StatelessWidget {
  const PackagePhoto({
    super.key,
    required this.source,
    required this.height,
    this.width = double.infinity,
    this.alignment = Alignment.topCenter,
  });

  final String source;
  final double height;
  final double width;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      height: height,
      width: width,
      color: AppColors.surfaceVariant,
      child: const Icon(Icons.image_outlined, size: 48),
    );

    if (source.startsWith('assets/')) {
      return Image.asset(
        source,
        height: height,
        width: width,
        fit: BoxFit.cover,
        alignment: alignment,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    return Image.network(
      source,
      height: height,
      width: width,
      fit: BoxFit.cover,
      alignment: alignment,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}
