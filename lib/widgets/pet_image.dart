import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Imagem de pet. Aceita em `source`:
///   - base64 (foto enviada pelo abrigo e salva no Firestore)
///   - 'https://...'   -> internet
///   - 'assets/...'    -> arquivo do projeto
///   - null            -> placeholder (usa o emoji do tipo do animal, se houver)
class PetImage extends StatelessWidget {
  const PetImage({
    super.key,
    this.source,
    this.width,
    this.height,
    this.borderRadius = BorderRadius.zero,
    this.fit = BoxFit.cover,
    this.label,
    this.emoji,
    this.iconSize = 40,
  });

  final String? source;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final BoxFit fit;
  final String? label;
  final String? emoji;
  final double iconSize;

  // Evita decodificar o mesmo base64 a cada rebuild.
  static final Map<String, Uint8List> _cache = {};

  Uint8List? _decode(String src) {
    final cached = _cache[src];
    if (cached != null) return cached;
    try {
      final bytes = base64Decode(src);
      _cache[src] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(
      label: label,
      emoji: emoji,
      iconSize: iconSize,
    );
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
    } else if (src.startsWith('assets/')) {
      child = Image.asset(
        src,
        fit: fit,
        errorBuilder: (_, __, ___) => placeholder,
      );
    } else {
      final bytes = _decode(src);
      child = bytes == null
          ? placeholder
          : Image.memory(
              bytes,
              fit: fit,
              gaplessPlayback: true,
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
  const _Placeholder({this.label, this.emoji, required this.iconSize});
  final String? label;
  final String? emoji;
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
            if (emoji != null)
              Text(emoji!, style: TextStyle(fontSize: iconSize))
            else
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
