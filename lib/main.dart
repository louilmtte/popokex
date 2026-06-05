import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

/// Point d'entrée de l'application PopoKex.
///
/// On encapsule l'application dans un [ProviderScope] afin que tous les
/// providers Riverpod soient accessibles depuis n'importe quel widget de
/// l'arbre. Les overrides éventuels (ex: injection d'une base Isar déjà
/// ouverte) sont ajoutés ici lors du bootstrap.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO(bootstrap): initialiser Isar, charger le thème persistant, etc.
  runApp(
    const ProviderScope(
      child: PopoKexApp(),
    ),
  );
}
