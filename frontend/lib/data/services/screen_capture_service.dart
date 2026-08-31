import 'dart:io';

import 'package:flutter/services.dart';

import '../models/translation_block.dart';

class ScreenCaptureResult {
  final File file;
  final int width;
  final int height;
  final String signature;

  const ScreenCaptureResult({
    required this.file,
    required this.width,
    required this.height,
    required this.signature,
  });
}

/// Pont vers MediaProjection et les calques de traduction Android natifs.
class ScreenCaptureService {
  static const MethodChannel _channel =
      MethodChannel('com.screentranslator/screen_capture');

  void listen({
    Future<void> Function(dynamic message)? onCommand,
    void Function(dynamic message)? onStatus,
  }) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'overlayCommand' && onCommand != null) {
        await onCommand(call.arguments);
      } else if (call.method == 'overlayStatus' && onStatus != null) {
        onStatus(call.arguments);
      }
    });
  }

  Future<void> attachOverlayBridge() =>
      _channel.invokeMethod('attachOverlayBridge');

  Future<void> sendOverlayCommand(String command) =>
      _channel.invokeMethod('sendCommand', {'command': command});

  Future<void> sendOverlayStatus(String value, {String? message}) =>
      _channel.invokeMethod('sendOverlayStatus', {
        'value': value,
        if (message != null) 'message': message,
      });

  Future<bool> prepare() async =>
      await _channel.invokeMethod<bool>('prepareCapture') ?? false;

  Future<ScreenCaptureResult> capture() async {
    final raw = await _channel.invokeMapMethod<String, dynamic>('captureScreen');
    if (raw == null || raw['path'] is! String) {
      throw const FormatException('Réponse de capture Android invalide');
    }
    return ScreenCaptureResult(
      file: File(raw['path'] as String),
      width: raw['width'] as int,
      height: raw['height'] as int,
      signature: raw['signature'] as String? ?? '',
    );
  }

  Future<void> showTranslations(
    List<TranslationBlock> blocks, {
    required int captureWidth,
    required int captureHeight,
  }) async {
    await _channel.invokeMethod('showTranslations', {
      'captureWidth': captureWidth,
      'captureHeight': captureHeight,
      'blocks': blocks.map((block) => block.toOverlayJson()).toList(),
    });
  }

  Future<void> clearTranslations() =>
      _channel.invokeMethod('clearTranslations');

  Future<void> stop() => _channel.invokeMethod('stopCapture');
}
