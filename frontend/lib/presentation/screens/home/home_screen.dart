import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/permission_helper.dart';
import '../../../data/services/ocr_service.dart';
import '../../../data/services/screen_capture_service.dart';
import '../../../data/services/settings_service.dart';
import '../../../data/services/translation_service.dart';
import '../../widgets/common/permission_banner.dart';
import '../../widgets/common/status_card.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final ScreenCaptureService _captureService = ScreenCaptureService();
  final OcrService _ocrService = OcrService();
  Timer? _automaticTimer;
  bool _serviceActive = false;
  bool _overlayPermission = false;
  bool _processing = false;
  bool _probing = false;
  bool _currentPageHandled = false;
  String? _lastProbeSignature;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _captureService.listen(onCommand: _onOverlayCommand);
    _refreshState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshState();
  }

  Future<void> _refreshState() async {
    final permissions = await PermissionHelper.checkAllPermissions();
    final active = await FlutterOverlayWindow.isActive();
    if (!mounted) return;
    setState(() {
      _overlayPermission = permissions['overlay'] ?? false;
      _serviceActive = active;
    });
    if (active) await _configureAutomaticRefresh();
  }

  Future<void> _onOverlayCommand(dynamic message) async {
    if (message is! Map) return;
    switch (message['command']) {
      case 'translate':
        await _performTranslation();
      case 'clear':
        await _captureService.clearTranslations();
        _currentPageHandled = true;
        _lastProbeSignature = null;
        await _sendStatus('idle');
      case 'close':
        await _stopOverlayService();
    }
  }

  Future<void> _toggleService() async {
    if (_serviceActive) {
      await _stopOverlayService();
      return;
    }
    if (!_overlayPermission) {
      final granted = await PermissionHelper.requestAllPermissions(context);
      if (!granted) return;
      await _refreshState();
    }
    final captureGranted = await _captureService.prepare();
    if (!captureGranted || !mounted) return;
    await FlutterOverlayWindow.showOverlay(
      enableDrag: true,
      overlayTitle: AppStrings.appName,
      overlayContent: AppStrings.serviceRunning,
      flag: OverlayFlag.defaultFlag,
      visibility: NotificationVisibility.visibilityPrivate,
      positionGravity: PositionGravity.auto,
      width: 80,
      height: 80,
    );
    await _captureService.attachOverlayBridge();
    if (mounted) setState(() => _serviceActive = true);
    await _configureAutomaticRefresh();
  }

  Future<void> _stopOverlayService() async {
    _automaticTimer?.cancel();
    _automaticTimer = null;
    _lastProbeSignature = null;
    _currentPageHandled = false;
    await _captureService.clearTranslations();
    await FlutterOverlayWindow.closeOverlay();
    await _captureService.stop();
    if (mounted) setState(() => _serviceActive = false);
  }

  Future<void> _configureAutomaticRefresh() async {
    _automaticTimer?.cancel();
    final settings = await SettingsService.create();
    if (!settings.autoScroll || !_serviceActive) return;
    _automaticTimer = Timer.periodic(
      const Duration(milliseconds: AppConstants.scrollStopDelayMs),
      (_) => _checkForPageChange(),
    );
  }

  /// Capture de contrôle silencieuse. Les traductions restent affichées durant
  /// cette comparaison et ne sont effacées que si l'écran a réellement changé.
  Future<void> _checkForPageChange() async {
    if (_processing || _probing || !_serviceActive) return;
    _probing = true;
    File? probeFile;
    try {
      final probe = await _captureService.capture();
      probeFile = probe.file;
      final signature = probe.signature;

      if (_lastProbeSignature == null) {
        _lastProbeSignature = signature;
        if (!_currentPageHandled) await _performTranslation();
        return;
      }

      if (_screenChanged(_lastProbeSignature!, signature)) {
        _lastProbeSignature = null;
        _currentPageHandled = false;
        await _performTranslation();
      }
    } catch (error, stackTrace) {
      debugPrint('Échec de la détection de défilement: $error\n$stackTrace');
    } finally {
      if (probeFile != null && await probeFile.exists()) {
        await probeFile.delete();
      }
      _probing = false;
    }
  }

  Future<void> _performTranslation() async {
    if (_processing) return;
    _processing = true;
    File? temporaryFile;
    try {
      await _sendStatus('loading');
      // Les anciennes traductions ne doivent pas être relues par l'OCR.
      await _captureService.clearTranslations();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final capture = await _captureService.capture();
      temporaryFile = capture.file;

      final blocks = await _ocrService.extractBlocks(temporaryFile);
      if (blocks.isEmpty) {
        _currentPageHandled = true;
        _lastProbeSignature = null;
        await _sendStatus('noText');
        return;
      }
      final settings = await SettingsService.create();
      final translator = TranslationService(
        baseUrl: settings.serverUrl,
        appSecretKey: AppConstants.appSecretKey,
      );
      final result = await translator.translate(
        blocks,
        source: settings.sourceLang,
        target: settings.targetLang,
      );
      translator.dispose();
      if (result.isSuccess) {
        await _captureService.showTranslations(
          result.blocks,
          captureWidth: capture.width,
          captureHeight: capture.height,
        );
      } else {
        // Ne jamais masquer la page avec une copie du texte original quand le
        // backend est indisponible ou refuse l'authentification.
        await _captureService.clearTranslations();
      }
      _currentPageHandled = true;
      // La prochaine sonde créera une nouvelle référence incluant les calques
      // traduits; ils resteront ensuite visibles jusqu'au prochain défilement.
      _lastProbeSignature = null;
      await _sendStatus(
        result.isSuccess ? 'translated' : 'fallback',
        message: result.errorMessage,
      );
    } catch (error, stackTrace) {
      _currentPageHandled = true;
      _lastProbeSignature = null;
      debugPrint('Échec du parcours de traduction: $error\n$stackTrace');
      await _sendStatus('error', message: error.toString());
    } finally {
      if (temporaryFile != null && await temporaryFile.exists()) {
        await temporaryFile.delete();
      }
      _processing = false;
    }
  }

  bool _screenChanged(String previous, String current) {
    if (previous.isEmpty || current.isEmpty || previous.length != current.length) {
      return true;
    }
    var differences = 0;
    final threshold = (previous.length * 0.05).ceil();
    for (var index = 0; index < previous.length; index++) {
      if (previous[index] != current[index] && ++differences > threshold) {
        return true;
      }
    }
    return false;
  }

  Future<void> _sendStatus(String value, {String? message}) =>
      _captureService.sendOverlayStatus(value, message: message);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _automaticTimer?.cancel();
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: AppStrings.settingsTitle,
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              await _configureAutomaticRefresh();
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_overlayPermission)
                PermissionBanner(onTap: () async {
                  await PermissionHelper.requestAllPermissions(context);
                  await _refreshState();
                }),
              const SizedBox(height: 16),
              StatusCard(isActive: _serviceActive),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _toggleService,
                  icon: Icon(_serviceActive
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_outlined),
                  label: Text(_serviceActive
                      ? AppStrings.serviceDeactivate
                      : AppStrings.serviceActivate),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _serviceActive
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text('Comment utiliser', style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 12),
              ...[
                'Activez le service et autorisez la capture',
                'Ouvrez votre webtoon ou navigateur',
                'Touchez la bulle pour traduire la page',
                'Maintenez la bulle pour effacer ou fermer',
              ].asMap().entries.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text('${entry.key + 1}', style: const TextStyle(
                      color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold,
                    )),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(entry.value)),
                ]),
              )),
            ],
          ),
        ),
      ),
    );
  }
}
