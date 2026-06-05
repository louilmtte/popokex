import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/cards/presentation/pages/card_detail_page.dart';

/// Widget racine de l'application.
///
/// Le thème est forcé en mode sombre (Neo-Dark) conformément à l'identité
/// visuelle. La navigation réelle sera branchée sur `go_router` ; pour la
/// démonstration de la feature « Détail d'une carte », on ouvre directement
/// la page de détail avec une carte de démonstration.
class PopoKexApp extends ConsumerWidget {
  const PopoKexApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'PopoKex',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Écran d'accueil temporaire : détail d'une carte de démonstration.
      home: const CardDetailPage(cardId: 'swsh4-25'),
    );
  }
}
