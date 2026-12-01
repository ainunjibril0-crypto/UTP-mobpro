import 'package:flutter/material.dart';

/// Gambar bendera dengan placeholder saat loading / gagal dimuat.
class FlagImage extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  final double radius;

  const FlagImage({
    super.key,
    required this.url,
    this.width = 56,
    this.height = 38,
    this.radius = 6,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: width,
      height: height,
      color: cs.surfaceContainerHighest,
      child: Icon(Icons.flag_outlined, size: height * 0.5),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url.isEmpty
          ? placeholder
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (context, error, stack) => placeholder,
            ),
    );
  }
}
