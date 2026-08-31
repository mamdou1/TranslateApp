import 'package:flutter/material.dart';

import '../../../data/services/screen_capture_service.dart';
import '../../widgets/overlay/floating_bubble.dart';

@pragma('vm:entry-point')
void overlayMain() => runApp(const OverlayApp());

class OverlayApp extends StatelessWidget {
  const OverlayApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: OverlayEntryPoint(),
      );
}

/// Petite fenêtre interactive; les traductions sont des fenêtres Android
/// séparées et non tactiles pour ne pas bloquer le lecteur de webtoon.
class OverlayEntryPoint extends StatefulWidget {
  const OverlayEntryPoint({super.key});

  @override
  State<OverlayEntryPoint> createState() => _OverlayEntryPointState();
}

class _OverlayEntryPointState extends State<OverlayEntryPoint> {
  final ScreenCaptureService _bridge = ScreenCaptureService();
  OverlayStatus _status = OverlayStatus.idle;

  @override
  void initState() {
    super.initState();
    _bridge.listen(onStatus: (message) {
      if (message is! Map || !mounted) return;
      final value = message['value']?.toString();
      setState(() {
        _status = OverlayStatus.values.firstWhere(
          (status) => status.name == value,
          orElse: () => OverlayStatus.error,
        );
      });
    });
  }

  Future<void> _send(String command) =>
      _bridge.sendOverlayCommand(command);

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: FloatingBubble(
            status: _status,
            onTap: () => _send('translate'),
            onClear: () => _send('clear'),
            onClose: () => _send('close'),
          ),
        ),
      );
}

enum OverlayStatus { idle, loading, translated, noText, error, fallback }
