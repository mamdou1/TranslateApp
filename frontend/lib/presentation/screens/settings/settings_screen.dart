import 'package:flutter/material.dart';
import '../../../core/constants/strings.dart';
import '../../../data/services/settings_service.dart';

/// Écran des paramètres utilisateur
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late SettingsService _settings;
  final _serverUrlCtrl = TextEditingController();
  bool _autoScroll = false;
  bool _darkMode   = true;
  bool _loading    = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _settings = await SettingsService.create();
    setState(() {
      _serverUrlCtrl.text = _settings.serverUrl;
      _autoScroll         = _settings.autoScroll;
      _darkMode           = _settings.darkMode;
      _loading            = false;
    });
  }

  Future<void> _saveSettings() async {
    await _settings.setServerUrl(_serverUrlCtrl.text.trim());
    await _settings.setAutoScroll(_autoScroll);
    await _settings.setDarkMode(_darkMode);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paramètres enregistrés')),
      );
    }
  }

  @override
  void dispose() {
    _serverUrlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ── Serveur ────────────────────────────────────────────────
                _sectionTitle('Serveur Backend'),
                TextFormField(
                  controller: _serverUrlCtrl,
                  decoration: const InputDecoration(
                    labelText: AppStrings.settingsServerUrl,
                    hintText: 'https://VOTRE_VPS_IP:3000',
                    prefixIcon: Icon(Icons.dns_outlined),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                ),
                const SizedBox(height: 24),

                // ── Traduction ─────────────────────────────────────────────
                _sectionTitle('Traduction'),
                SwitchListTile(
                  title: const Text(AppStrings.settingsAutoScroll),
                  subtitle: const Text(
                    'Traduit automatiquement après 1,5s d\'arrêt de défilement',
                  ),
                  value   : _autoScroll,
                  onChanged: (v) => setState(() => _autoScroll = v),
                ),
                const SizedBox(height: 24),

                // ── Affichage ──────────────────────────────────────────────
                _sectionTitle('Affichage'),
                SwitchListTile(
                  title: const Text(AppStrings.settingsDarkMode),
                  subtitle: const Text('Recommandé pour la lecture de manga'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                  value   : _darkMode,
                  onChanged: (v) => setState(() => _darkMode = v),
                ),
                const SizedBox(height: 32),

                // ── Enregistrer ────────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _saveSettings,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text(AppStrings.settingsSave),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      )),
  );
}
