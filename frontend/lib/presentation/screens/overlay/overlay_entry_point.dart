import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import '../../widgets/overlay/floating_bubble.dart';
import '../../widgets/overlay/translation_layer.dart';
import '../../../data/models/translation_block.dart';
import '../../../data/services/ocr_service.dart';
import '../../../data/services/translation_service.dart';

/// Point d'entrée de l'overlay système Android.
/// Ce widget est affiché PAR-DESSUS toutes les autres applications.
/// Il est rendu dans une fenêtre système séparée via flutter_overlay_window.
///
/// @pragma('vm:entry-point') est obligatoire pour que Flutter
/// reconnaisse ce point d'entrée dans le contexte d'une fenêtre système.
@pragma('vm:entry-point')
void overlayMain() {
  runApp(const OverlayApp());
}

class OverlayApp extends StatelessWidget {
  const OverlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OverlayEntryPoint(),
    );
  }
}

/// Écran overlay principal — contient la bulle flottante et le calque de traduction
class OverlayEntryPoint extends StatefulWidget {
  const OverlayEntryPoint({super.key});
  @override
  State<OverlayEntryPoint> createState() => _OverlayEntryPointState();
}

class _OverlayEntryPointState extends State<OverlayEntryPoint> {
  final OcrService         _ocrService         = OcrService();
  final TranslationService _translationService = TranslationService();

  List<TranslationBlock> _translatedBlocks = [];
  OverlayStatus _status = OverlayStatus.idle;

  Future<void> _onTranslateTap() async {
    if (_status == OverlayStatus.loading) return;

    setState(() {
      _status = OverlayStatus.loading;
      _translatedBlocks = [];
    });

    try {
      // 1. Capture d'écran via MediaProjection
      // Note : la capture réelle nécessite un MethodChannel natif Android
      // Voir android/app/src/main/java/com/screentranslator/ScreenCaptureService.kt
      final imageFile = await _captureScreen();
      if (imageFile == null) {
        setState(() => _status = OverlayStatus.error);
        return;
      }

      // 2. OCR local (Google ML Kit)
      final ocrBlocks = await _ocrService.extractBlocks(imageFile);

      if (ocrBlocks.isEmpty) {
        setState(() => _status = OverlayStatus.noText);
        return;
      }

      // 3. Traduction via backend
      final result = await _translationService.translate(ocrBlocks);

      setState(() {
        _translatedBlocks = result.blocks;
        _status = result.isSuccess
            ? OverlayStatus.translated
            : OverlayStatus.fallback;
      });

      // 4. Nettoyage du fichier temporaire
      await imageFile.delete();

    } catch (_) {
      setState(() => _status = OverlayStatus.error);
    }
  }

  void _onClearOverlay() {
    setState(() {
      _translatedBlocks = [];
      _status = OverlayStatus.idle;
    });
  }

  // Placeholder — implémentation native dans ScreenCaptureService.kt
  Future<dynamic> _captureScreen() async => null;

  @override
  void dispose() {
    _ocrService.dispose();
    _translationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Calque de traduction (blocs français positionnés sur l'écran)
        if (_translatedBlocks.isNotEmpty)
          TranslationLayer(blocks: _translatedBlocks),

        // Bulle flottante de contrôle
        FloatingBubble(
          status   : _status,
          onTap    : _onTranslateTap,
          onClear  : _onClearOverlay,
        ),
      ],
    );
  }
}

enum OverlayStatus { idle, loading, translated, noText, error, fallback }
