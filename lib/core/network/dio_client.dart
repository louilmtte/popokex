import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

/// Expose une instance [Dio] configurée et partagée dans tout le graphe de
/// providers. Centraliser la config (timeouts, intercepteurs, base URL)
/// garantit un comportement réseau homogène.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      // URL de la TCG API (placeholder — à remplacer par la vraie config).
      baseUrl: 'https://api.pokemontcg.io/v2/',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    PrettyDioLogger(
      requestHeader: false,
      requestBody: false,
      responseBody: false,
      compact: true,
    ),
  );

  return dio;
});
