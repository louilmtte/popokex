import 'package:equatable/equatable.dart';

/// Représente une erreur métier remontée jusqu'à la couche présentation.
///
/// Contrairement aux [Exception], les [Failure] sont des valeurs : elles
/// transitent dans des `Either<Failure, T>` (dartz) et n'interrompent pas le
/// flux d'exécution.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Échec lié à un appel réseau / API distante.
final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Erreur serveur inattendue.']);
}

/// Échec lié au cache local (Isar).
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Impossible de lire le cache local.']);
}

/// Absence de connexion réseau.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Aucune connexion Internet.']);
}

/// Ressource introuvable (ex: carte inexistante).
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Ressource introuvable.']);
}
