import 'dart:io';
import 'package:flutter/material.dart';
import '../../net/url.dart';
import '../app_scope.dart';
import '../models.dart';
import '../widgets/app_card.dart';
import '../widgets/gps_status_card.dart';
import '../widgets/relay_status.dart';
import 'tutorial_screen.dart';

/// Réglages. Pas de bouton « Enregistrer » global : chaque champ s'enregistre
/// quand on le valide (touche Entrée / coche) ou qu'on le quitte.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name;
  late final TextEditingController _serverUrl;
  late final TextEditingController _lat;
  late final TextEditingController _lon;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    final repo = AppScope.of(context);
    final s = repo.settings;
    _name = TextEditingController(text: repo.identity?.name ?? '');
    _serverUrl = TextEditingController(text: s.serverUrl);
    _lat = TextEditingController(text: s.myLat.toString());
    _lon = TextEditingController(text: s.myLon.toString());
    _init = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _serverUrl.dispose();
    _lat.dispose();
    _lon.dispose();
    super.dispose();
  }

  void _saved(String what) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$what enregistré')));
  }

  Future<void> _saveName() async {
    final repo = AppScope.of(context);
    final n = _name.text.trim();
    if (n.isEmpty) {
      _name.text = repo.identity?.name ?? '';
      return;
    }
    if (n == repo.identity?.name) return;
    await repo.renameIdentity(n);
    if (mounted) _saved('Prénom');
  }

  void _saveRelay() {
    final repo = AppScope.of(context);
    final url = normalizeRelayUrl(_serverUrl.text);
    final before = repo.settings.serverUrl;
    repo.updateSettings(repo.settings.copyWith(serverUrl: url));
    // Champ vidé : le dépôt revient au relais par défaut.
    _serverUrl.text = repo.settings.serverUrl;
    if (repo.settings.serverUrl != before) _saved('Relais');
  }

  void _savePosition() {
    final repo = AppScope.of(context);
    final lat = double.tryParse(_lat.text.replaceAll(',', '.')) ?? 0;
    final lon = double.tryParse(_lon.text.replaceAll(',', '.')) ?? 0;
    if (lat == repo.settings.myLat && lon == repo.settings.myLon) return;
    repo.updateSettings(repo.settings.copyWith(myLat: lat, myLon: lon));
    _saved('Position');
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final isMobile = Platform.isAndroid || Platform.isIOS;
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final s = repo.settings;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              const SectionLabel('Profil'),
              AppCard(
                child: TextField(
                  key: const Key('nameField'),
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                      labelText: 'Mon prénom', isDense: true),
                  onSubmitted: (_) => _saveName(),
                  onTapOutside: (_) {
                    FocusScope.of(context).unfocus();
                    _saveName();
                  },
                ),
              ),
              const SectionLabel('Connexion'),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      key: const Key('serverUrlField'),
                      controller: _serverUrl,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'Adresse du relais',
                        hintText: 'wss://mon-domaine/fl',
                        isDense: true,
                        suffixIcon: IconButton(
                          tooltip: 'Enregistrer',
                          icon: const Icon(Icons.check),
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            _saveRelay();
                          },
                        ),
                      ),
                      onSubmitted: (_) => _saveRelay(),
                    ),
                    const SizedBox(height: 10),
                    RelayStatusLabel(repo.relayStatus),
                    const SizedBox(height: 4),
                    const Text('Rien à régler : une invitation le change si besoin.',
                        style: TextStyle(fontSize: 13)),
                    if (Platform.isAndroid)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Bluetooth entre téléphones'),
                        subtitle: const Text('Expérimental, sans réseau'),
                        value: s.bluetoothEnabled,
                        onChanged: (v) => repo
                            .updateSettings(s.copyWith(bluetoothEnabled: v)),
                      ),
                  ],
                ),
              ),
              SectionLabel(isMobile ? 'Ma position' : 'Ma position (desktop)'),
              // Mobile : le vrai GPS est utilisé -> on montre son statut.
              // Desktop : pas de GPS -> on saisit la position à la main.
              isMobile
                  ? const GpsStatusCard()
                  : AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: const Key('myLatField'),
                              controller: _lat,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true, signed: true),
                              decoration: const InputDecoration(
                                  labelText: 'Latitude', isDense: true),
                              onSubmitted: (_) => _savePosition(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              key: const Key('myLonField'),
                              controller: _lon,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true, signed: true),
                              decoration: const InputDecoration(
                                  labelText: 'Longitude', isDense: true),
                              onSubmitted: (_) => _savePosition(),
                            ),
                          ),
                        ],
                      ),
                    ),
              const SectionLabel('Aide'),
              AppCard(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (routeContext) => TutorialScreen(
                            onDone: () => Navigator.pop(routeContext)))),
                child: const Row(
                  children: [
                    Icon(Icons.school_outlined, size: 22),
                    SizedBox(width: 12),
                    Expanded(child: Text('Revoir le tutoriel')),
                    Icon(Icons.chevron_right),
                  ],
                ),
              ),
              const SectionLabel('Thème'),
              AppCard(
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<AppThemeChoice>(
                    segments: const [
                      ButtonSegment(
                          value: AppThemeChoice.auto, label: Text('Auto')),
                      ButtonSegment(
                          value: AppThemeChoice.light, label: Text('Clair')),
                      ButtonSegment(
                          value: AppThemeChoice.dark, label: Text('Sombre')),
                    ],
                    selected: {s.themeMode},
                    onSelectionChanged: (sel) => repo
                        .updateSettings(s.copyWith(themeMode: sel.first)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
