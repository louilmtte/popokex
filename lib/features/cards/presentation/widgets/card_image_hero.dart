import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/pokemon_type_colors.dart';
import '../../../../core/widgets/shimmer_loading.dart';

/// Affiche l'image haute résolution de la carte avec :
/// - une lueur radiale teintée selon le type Pokémon,
/// - un placeholder shimmer pendant le chargement réseau,
/// - une [Hero] animation partagée avec les listes (transition fluide),
/// - un léger arrondi + ombre portée pour l'effet « carte premium ».
class CardImageHero extends StatelessWidget {
  const CardImageHero({
    super.key,
    required this.heroTag,
    required this.imageUrl,
    required this.type,
    this.height = 420,
  });

  final String heroTag;
  final String imageUrl;
  final PokemonType type;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Lueur d'ambiance derrière la carte.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: PokemonTypeColors.glow(type),
              ),
            ),
          ),
          Hero(
            tag: heroTag,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                fadeInDuration: const Duration(milliseconds: 350),
                placeholder: (context, _) => const ShimmerLoading(
                  width: 300,
                  height: 418,
                  borderRadius: 18,
                ),
                errorWidget: (context, _, __) => Container(
                  width: 300,
                  height: 418,
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.broken_image_outlined, size: 48),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
