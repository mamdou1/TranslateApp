import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

/// Gestion centralisée des permissions Android requises par l'application.
/// Permissions nécessaires :
///   - SYSTEM_ALERT_WINDOW  : afficher l'overlay par-dessus les autres apps
///   - MediaProjection      : capture d'écran (demandée au runtime via Intent)
class PermissionHelper {
  /// Vérifie et demande toutes les permissions requises.
  /// Retourne true si tout est accordé.
  static Future<bool> requestAllPermissions(BuildContext context) async {
    // 1. Permission overlay (SYSTEM_ALERT_WINDOW)
    final overlayGranted = await _requestOverlayPermission(context);
    if (!overlayGranted) return false;

    // Android 13+ peut refuser la notification des services foreground.
    // Un refus ne bloque pas les anciennes versions ni le dialogue système de
    // MediaProjection, mais la demande est effectuée explicitement.
    await Permission.notification.request();

    return true;
    // Note : MediaProjection est demandée au moment du déclenchement
    // de la capture (comportement Android standard)
  }

  static Future<bool> _requestOverlayPermission(BuildContext context) async {
    final hasPermission = await FlutterOverlayWindow.isPermissionGranted();
    if (hasPermission) return true;

    if (context.mounted) {
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('Permission requise'),
          content: const Text(
            'Manga Trad doit afficher une superposition '
            'sur les autres applications pour afficher les traductions.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Plus tard'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Autoriser'),
            ),
          ],
        ),
      );
      if (confirmed != true) return false;
    }

    await FlutterOverlayWindow.requestPermission();
    return await FlutterOverlayWindow.isPermissionGranted();
  }

  /// Vérifie si toutes les permissions sont actives (pour l'écran d'accueil)
  static Future<Map<String, bool>> checkAllPermissions() async {
    return {
      'overlay': await FlutterOverlayWindow.isPermissionGranted(),
    };
  }
}
