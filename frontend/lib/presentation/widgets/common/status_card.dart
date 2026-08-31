import 'package:flutter/material.dart';

/// Carte affichant l'état actuel du service de traduction sur l'écran d'accueil
class StatusCard extends StatelessWidget {
  final bool isActive;

  const StatusCard({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isActive ? Colors.green : Colors.grey;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width : 12,
              height: 12,
              decoration: BoxDecoration(
                color : color,
                shape : BoxShape.circle,
                boxShadow: isActive ? [
                  BoxShadow(color: color.withValues(alpha: 0.5),
                    blurRadius: 8, spreadRadius: 2)
                ] : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isActive ? 'Service actif' : 'Service arrêté',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isActive
                        ? 'La bulle flottante est visible sur votre écran'
                        : 'Activez le service pour commencer à traduire',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(
              isActive ? Icons.translate_rounded : Icons.translate_outlined,
              color: color,
              size: 32,
            ),
          ],
        ),
      ),
    );
  }
}
