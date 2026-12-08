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

  bool get _isNetwork => path.startsWith('https://');

  Widget _placeholder() => Container(
    height: height,
    width: width,
    color: const Color(0xFFEFE7F8),
    alignment: Alignment.center,
    child: const Icon(Icons.broken_image_outlined, color: Color(0xFF6B4FA0)),
  );

  @override
  Widget build(BuildContext context) {
    if (_isNetwork) {
      return Image.network(
        path,
        height: height,
        width: width,
        fit: fit,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(
          height: height,
          width: width,
          color: const Color(0xFFEFE7F8),
          alignment: Alignment.center,
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
        errorBuilder: (_, __, ___) => _placeholder(),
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