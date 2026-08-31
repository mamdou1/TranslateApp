import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/translation_block.dart';
import '../../core/constants/app_constants.dart';

/// Service de traduction — Communique avec le backend Node.js/Express.
/// Envoie les blocs OCR et reçoit les traductions françaises.
class TranslationService {
  final http.Client _client;
  final String baseUrl;
  final String appSecretKey;

  TranslationService({
    http.Client? client,
    String? baseUrl,
    String? appSecretKey,
  })  : _client = client ?? http.Client(),
        baseUrl = (baseUrl ?? AppConstants.backendBaseUrl)
            .replaceFirst(RegExp(r'/+$'), ''),
        appSecretKey = appSecretKey ?? AppConstants.appSecretKey;

  /// Envoie les blocs OCR au backend et retourne les blocs traduits.
  /// En cas d'erreur réseau, retourne les blocs originaux (fallback CDC §2.2).
  Future<TranslationResult> translate(
    List<TranslationBlock> blocks, {
    String source = AppConstants.defaultSourceLang,
    String target = AppConstants.defaultTargetLang,
  }) async {
    if (blocks.isEmpty) {
      return TranslationResult.empty();
    }

    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl${AppConstants.translateEndpoint}'),
            headers: {
              'Content-Type'  : 'application/json',
              'Authorization' : 'Bearer $appSecretKey',
            },
            body: jsonEncode({
              'blocks': blocks.map((b) => b.toRequestJson()).toList(),
              'source': source,
              'target': target,
            }),
          )
          .timeout(
            const Duration(milliseconds: AppConstants.requestTimeoutMs),
          );

      if (response.statusCode == 200) {
        final data = TranslationResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
        return TranslationResult.success(data.results, data.meta.elapsedMs);
      }

      // Erreur HTTP → fallback texte original
      return TranslationResult.fallback(blocks, 'HTTP ${response.statusCode}');

    } on Exception catch (e) {
      // Timeout, pas de réseau → fallback texte original (CDC §2.2)
      return TranslationResult.fallback(blocks, e.toString());
    }
  }

  void dispose() => _client.close();
}

/// Résultat d'une opération de traduction
class TranslationResult {
  final List<TranslationBlock> blocks;
  final bool isSuccess;
  final bool isFallback;
  final String? errorMessage;
  final int elapsedMs;

  const TranslationResult._({
    required this.blocks,
    required this.isSuccess,
    required this.isFallback,
    this.errorMessage,
    this.elapsedMs = 0,
  });

  factory TranslationResult.success(List<TranslationBlock> blocks, int ms) =>
      TranslationResult._(blocks: blocks, isSuccess: true, isFallback: false, elapsedMs: ms);

  factory TranslationResult.fallback(List<TranslationBlock> original, String error) =>
      TranslationResult._(
        blocks       : original,
        isSuccess    : false,
        isFallback   : true,
        errorMessage : error,
      );

  factory TranslationResult.empty() =>
      const TranslationResult._(blocks: [], isSuccess: true, isFallback: false);
}
