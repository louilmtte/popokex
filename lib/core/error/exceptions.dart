/// Exceptions techniques levées par les data sources.
///
/// Elles sont rattrapées dans les implémentations de repository puis
/// converties en [Failure] avant de remonter vers le domaine.

/// Levée lorsqu'une API distante répond avec un statut d'erreur.
class ServerException implements Exception {
  const ServerException([this.message = 'Erreur serveur']);
  final String message;
}

/// Levée lorsqu'une lecture/écriture du cache local échoue.
class CacheException implements Exception {
  const CacheException([this.message = 'Erreur de cache']);
  final String message;
}

/// Levée en l'absence de connectivité réseau.
class NetworkException implements Exception {
  const NetworkException([this.message = 'Pas de réseau']);
  final String message;
}
