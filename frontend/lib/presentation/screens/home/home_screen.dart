import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import '../settings/settings_screen.dart';
import '../../widgets/common/status_card.dart';
import '../../widgets/common/permission_banner.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/permission_helper.dart';

/// Écran principal de l'application.
/// Permet d'activer/désactiver le service de traduction
/// et affiche l'état des permissions.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _serviceActive    = false;
  bool _overlayPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-vérifie les permissions quand l'utilisateur revient des paramètres
    if (state == AppLifecycleState.resumed) _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final perms = await PermissionHelper.checkAllPermissions();
    if (mounted) {
      setState(() {
        _overlayPermission = perms['overlay'] ?? false;
      });
    }
  }

  Future<void> _toggleService() async {
    if (!_overlayPermission) {
      final granted = await PermissionHelper.requestAllPermissions(context);
      if (!granted) return;
      await _checkPermissions();
    }

    setState(() => _serviceActive = !_serviceActive);

    if (_serviceActive) {
      await _startOverlayService();
    } else {
      await _stopOverlayService();
    }
  }

  Future<void> _requestPermissions() async {
    final granted = await PermissionHelper.requestAllPermissions(context);
    if (!granted) return;
    await _checkPermissions();
  }

  Future<void> _startOverlayService() async {
    await FlutterOverlayWindow.showOverlay(
      enableDrag       : true,
      overlayTitle     : AppStrings.appName,
      overlayContent   : AppStrings.serviceRunning,
      flag             : OverlayFlag.defaultFlag,
      visibility       : NotificationVisibility.visibilityPublic,
      positionGravity  : PositionGravity.auto,
      width            : 80,
      height           : 80,
    );
  }

  Future<void> _stopOverlayService() async {
    await FlutterOverlayWindow.closeOverlay();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bannière permission manquante
              if (!_overlayPermission)
                PermissionBanner(onTap: _requestPermissions),

              const SizedBox(height: 16),

              // Carte statut service
              StatusCard(isActive: _serviceActive),

              const SizedBox(height: 24),

              // Bouton principal activation
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _toggleService,
                  icon: Icon(
                    _serviceActive
                        ? Icons.stop_circle_outlined
                        : Icons.play_circle_outlined,
                  ),
                  label: Text(
                    _serviceActive
                        ? AppStrings.serviceDeactivate
                        : AppStrings.serviceActivate,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _serviceActive
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Instructions
              _buildInstructions(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructions(ThemeData theme) {
    final steps = [
      ('1', 'Activez le service ci-dessus'),
      ('2', 'Ouvrez votre app Webtoon ou navigateur'),
      ('3', 'Appuyez sur la bulle flottante pour traduire'),
      ('4', 'Appui long sur la bulle pour les options'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Comment utiliser', style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        )),
        const SizedBox(height: 12),
        ...steps.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: theme.colorScheme.primary,
                child: Text(s.$1,
                  style: const TextStyle(color: Colors.white, fontSize: 12,
                      fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(s.$2, style: theme.textTheme.bodyMedium)),
            ],
          ),
        )),
      ],
    );
  }
}
