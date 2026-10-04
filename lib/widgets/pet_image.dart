import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Imagem de pet com placeholder.
///
/// Uso:
///   PetImage(source: pet.imageUrl)               // placeholder se for null
///   PetImage(source: 'assets/images/thor.jpg')   // asset
///   PetImage(source: 'https://site.com/thor.jpg')// rede
///
/// Para trocar o placeholder por uma foto real, basta preencher `source`.
class PetImage extends StatelessWidget {
  const PetImage({
    super.key,
    this.source,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
    this.label,
    this.iconSize = 40,
  });

  final String? source;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final BoxFit fit;
  final String? label;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(label: label, iconSize: iconSize);
    final src = source;

    Widget child;
    if (src == null || src.isEmpty) {
      child = placeholder;
    } else if (src.startsWith('http')) {
      child = Image.network(
        src,
        fit: fit,
        errorBuilder: (_, __, ___) => placeholder,
      );
    } else {
      child = Image.asset(
        src,
        fit: fit,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(width: width, height: height, child: child),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.label, required this.iconSize});
  final String? label;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF5E6D8), Color(0xFFEBD3BF)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.pets,
              size: iconSize,
              color: AppColors.terracotta.withOpacity(0.45),
            ),
            if (label != null) ...[
              const SizedBox(height: 6),
              Text(
                label!,
                style: AppText.body(
                  12,
                  color: AppColors.brownSoft,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
