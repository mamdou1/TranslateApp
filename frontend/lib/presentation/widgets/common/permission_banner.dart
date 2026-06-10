import 'package:flutter/material.dart';

/// Bandeau d'avertissement affiché si une permission est manquante
class PermissionBanner extends StatelessWidget {
  final VoidCallback onTap;

  const PermissionBanner({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.orange.shade800,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Permission d\'affichage manquante — Appuyez pour autoriser',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
