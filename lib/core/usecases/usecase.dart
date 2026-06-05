import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failures.dart';

/// Contrat commun à tous les cas d'usage (use cases) de l'application.
///
/// [Type] est le résultat attendu, [Params] les paramètres d'entrée.
/// Le retour est un `Either<Failure, Type>` : à gauche l'échec, à droite la
/// valeur. Cela force l'appelant à traiter explicitement les erreurs.
abstract interface class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// À utiliser comme [Params] pour les use cases sans argument.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
