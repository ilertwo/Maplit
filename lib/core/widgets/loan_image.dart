import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class LoanImage extends StatelessWidget {
  final String path;
  final double? height;
  final double? width;
  final BoxFit fit;

  const LoanImage(
      this.path, {
        super.key,
        this.height,
        this.width,
        this.fit = BoxFit.cover,
      });

  bool get _isNetwork =>
      path.startsWith('http://') || path.startsWith('https://');

  Widget _placeholder() => Container(
    height: height,
    width: width,
    color: const Color(0xFFEFE7F8),
    alignment: Alignment.center,
    child: const Icon(Icons.broken_image_outlined, color: Color(0xFF6B4FA0)),
  );

  Widget _loading() => Container(
    height: height,
    width: width,
    color: const Color(0xFFEFE7F8),
    alignment: Alignment.center,
    child: const CircularProgressIndicator(strokeWidth: 2),
  );

  @override
  Widget build(BuildContext context) {
    if (_isNetwork) {
      return CachedNetworkImage(
        imageUrl: path,
        height: height,
        width: width,
        fit: fit,
        placeholder: (_, __) => _loading(),
        errorWidget: (_, __, ___) => _placeholder(),
      );
    }
    return Image.asset(
      path,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }
}