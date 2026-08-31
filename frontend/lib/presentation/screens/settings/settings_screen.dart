import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../../core/constants/strings.dart';
import '../../../core/constants/app_constants.dart';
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
  String _sourceLang = 'en';
  String _targetLang = 'fr';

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
      _sourceLang         = _settings.sourceLang;
      _targetLang         = _settings.targetLang;
      if (!AppConstants.sourceLanguages.containsKey(_sourceLang)) {
        _sourceLang = AppConstants.defaultSourceLang;
      }
      if (!AppConstants.targetLanguages.containsKey(_targetLang)) {
        _targetLang = AppConstants.defaultTargetLang;
      }
      _loading            = false;
    });
  }

  Future<void> _saveSettings() async {
    final serverUrl = _serverUrlCtrl.text.trim();
    final uri = Uri.tryParse(serverUrl);
    final allowedScheme = uri?.scheme == 'https' ||
        (kDebugMode && uri?.scheme == 'http');
    if (uri == null || !allowedScheme || uri.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(kDebugMode
            ? 'Saisissez une URL HTTP ou HTTPS valide'
            : 'Saisissez une URL HTTPS valide')),
      );
      return;
    }
    await _settings.setServerUrl(serverUrl);
    await _settings.setAutoScroll(_autoScroll);
    await _settings.setDarkMode(_darkMode);
    await _settings.setSourceLang(_sourceLang);
    await _settings.setTargetLang(_targetLang);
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
                DropdownButtonFormField<String>(
                  initialValue: _sourceLang,
                  decoration: const InputDecoration(
                    labelText: AppStrings.settingsSourceLang,
                    border: OutlineInputBorder(),
                  ),
                  items: AppConstants.sourceLanguages.entries
                      .map((entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => _sourceLang = value ?? 'en'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _targetLang,
                  decoration: const InputDecoration(
                    labelText: AppStrings.settingsTargetLang,
                    border: OutlineInputBorder(),
                  ),
                  items: AppConstants.targetLanguages.entries
                      .map((entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => _targetLang = value ?? 'fr'),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text(AppStrings.settingsAutoScroll),
                  subtitle: const Text(
                    'Vérifie la page toutes les 4 s et ignore les pages inchangées',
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
