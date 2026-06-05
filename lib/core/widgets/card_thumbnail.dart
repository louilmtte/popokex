import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'shimmer_loading.dart';

/// Vignette d'image de carte optimisée pour les listes/grilles/carrousels.
///
/// Performances :
/// - `memCacheWidth` décode l'image à la résolution d'affichage (mémoire ↓).
/// - `cached_network_image` met en cache disque + mémoire (pas de re-fetch).
/// - placeholder shimmer pour un chargement perçu fluide.
class CardThumbnail extends StatelessWidget {
  const CardThumbnail({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = 14,
    this.heroTag,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheW = width == null ? null : (width! * dpr).round();

    Widget image = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      memCacheWidth: cacheW,
      fadeInDuration: const Duration(milliseconds: 300),
      placeholder: (_, __) => ShimmerLoading(
        width: width,
        height: height,
        borderRadius: borderRadius,
      ),
      errorWidget: (_, __, ___) => Container(
        width: width,
        height: height,
        color: AppColors.surfaceElevated,
        child: const Icon(Icons.image_not_supported_outlined,
            color: AppColors.textTertiary),
      ),
    );

    if (heroTag != null) {
      image = Hero(tag: heroTag!, child: image);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: image,
    );
  }
}
