import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/navigation/main_shell.dart';
import 'core/theme/app_theme.dart';

/// Widget racine de l'application.
///
/// Le thème est forcé en mode sombre (Neo-Dark) conformément à l'identité
/// visuelle. L'accueil est la coquille [MainShell] qui héberge les onglets
/// (Accueil, Recherche, Scanner, Collection, Statistiques).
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
      // Coquille principale : onglets + barre de navigation.
      home: const MainShell(),
    );
  }
}
