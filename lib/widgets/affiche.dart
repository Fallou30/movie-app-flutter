import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class Affiche extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  const Affiche({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final fond = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget vide() => Container(
          width: width,
          height: height,
          color: fond,
          child: const Icon(Icons.movie, color: Colors.grey),
        );

    if (url.isEmpty) return vide();
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, __) => Container(width: width, height: height, color: fond),
      errorWidget: (_, __, ___) => vide(),
    );
  }
}