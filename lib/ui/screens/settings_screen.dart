import '../../app/version.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../net/url.dart';
import '../app_scope.dart';
import '../l10n.dart';
import '../models.dart';
import '../theme.dart';
import '../update_source.dart';
import '../widgets/app_card.dart';
import '../widgets/relay_status.dart';
import 'tutorial_screen.dart';

/// Réglages. Pas de bouton « Enregistrer » global : chaque champ s'enregistre
/// quand on le valide (touche Entrée / coche) ou qu'on le quitte.
class SettingsScreen extends StatefulWidget {
  /// Source des mises à jour (défaut : la vraie sur Android, aucune ailleurs).
  final UpdateSource? updates;
  const SettingsScreen({super.key, this.updates});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name;
  late final TextEditingController _serverUrl;
  late final TextEditingController _lat;
  late final TextEditingController _lon;
  bool _init = false;
  bool _checking = false;
  late final UpdateSource? _updates = widget.updates ?? defaultUpdateSource();

  /// « Vérifier » : cherche une mise à jour tout de suite et dit le résultat.
  Future<void> _checkUpdate(UpdateSource source) async {
    if (_checking) return;
    setState(() => _checking = true);
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    String text;
    SnackBarAction? action;
    try {
      final update = await source.available(force: true);
      if (update == null) {
        text = l.upToDate;
      } else {
        text = l.updateAvailable(update.name);
        action = SnackBarAction(
            label: l.install, onPressed: () => source.install(update));
      }
    } catch (_) {
      text = l.relayOffline; // « Hors ligne »
    }
    if (mounted) setState(() => _checking = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(text),
          action: action,
          duration: Duration(seconds: action == null ? 4 : 10)));
  }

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

  void _saved(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveName() async {
    final repo = AppScope.of(context);
    final n = _name.text.trim();
    if (n.isEmpty) {
      _name.text = repo.identity?.name ?? '';
      return;
    }
    if (n == repo.identity?.name) return;
    final saved = context.l10n.nameSaved;
    await repo.renameIdentity(n);
    if (mounted) _saved(saved);
  }

  void _saveRelay() {
    final repo = AppScope.of(context);
    final url = normalizeRelayUrl(_serverUrl.text);
    final before = repo.settings.serverUrl;
    repo.updateSettings(repo.settings.copyWith(serverUrl: url));
    // Champ vidé : le dépôt revient au relais par défaut.
    _serverUrl.text = repo.settings.serverUrl;
    if (repo.settings.serverUrl != before) _saved(context.l10n.relaySaved);
  }

  void _savePosition() {
    final repo = AppScope.of(context);
    final lat = double.tryParse(_lat.text.replaceAll(',', '.')) ?? 0;
    final lon = double.tryParse(_lon.text.replaceAll(',', '.')) ?? 0;
    if (lat == repo.settings.myLat && lon == repo.settings.myLon) return;
    repo.updateSettings(repo.settings.copyWith(myLat: lat, myLon: lon));
    _saved(context.l10n.positionSaved);
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final isMobile = Platform.isAndroid || Platform.isIOS;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final s = repo.settings;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              SectionLabel(l.settingsProfile),
              AppCard(
                child: TextField(
                  key: const Key('nameField'),
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration:
                      InputDecoration(labelText: l.myName, isDense: true),
                  onSubmitted: (_) => _saveName(),
                  onTapOutside: (_) {
                    FocusScope.of(context).unfocus();
                    _saveName();
                  },
                ),
              ),
              SectionLabel(l.settingsConnection),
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
                        labelText: l.relayAddress,
                        hintText: 'wss://…',
                        isDense: true,
                        suffixIcon: IconButton(
                          tooltip: l.save,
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
                    Text(l.relayHint, style: const TextStyle(fontSize: 13)),
                    if (Platform.isAndroid)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l.bluetoothTitle),
                        subtitle: Text(l.bluetoothSubtitle),
                        value: s.bluetoothEnabled,
                        onChanged: (v) => repo
                            .updateSettings(s.copyWith(bluetoothEnabled: v)),
                      ),
                  ],
                ),
              ),
              // Ordinateur seulement : pas de GPS, la position se saisit à la
              // main. Sur téléphone, rien à régler ici : un souci de
              // localisation s'affiche sur la boussole (LocationAlert).
              if (!isMobile) ...[
                SectionLabel(l.settingsPositionDesktop),
                AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: const Key('myLatField'),
                              controller: _lat,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true, signed: true),
                              decoration: InputDecoration(
                                  labelText: l.latitude, isDense: true),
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
                              decoration: InputDecoration(
                                  labelText: l.longitude, isDense: true),
                              onSubmitted: (_) => _savePosition(),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
              SectionLabel(l.settingsHelp),
              AppCard(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (routeContext) => TutorialScreen(
                            onDone: () => Navigator.pop(routeContext)))),
                child: Row(
                  children: [
                    const Icon(Icons.school_outlined, size: 22),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l.replayTutorial)),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 0, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(l.appVersion('$kAppVersion ($kAppBuild)'),
                          style: TextStyle(
                              color: Theme.of(context)
                                  .extension<AppPalette>()!
                                  .textMuted,
                              fontSize: 13)),
                    ),
                    if (_updates case final source?)
                      TextButton(
                        onPressed:
                            _checking ? null : () => _checkUpdate(source),
                        child: Text(l.checkUpdate),
                      )
                    else
                      const SizedBox(height: 40),
                  ],
                ),
              ),
              SectionLabel(l.settingsTheme),
              AppCard(
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<AppThemeChoice>(
                    segments: [
                      ButtonSegment(
                          value: AppThemeChoice.auto, label: Text(l.themeAuto)),
                      ButtonSegment(
                          value: AppThemeChoice.light,
                          label: Text(l.themeLight)),
                      ButtonSegment(
                          value: AppThemeChoice.dark, label: Text(l.themeDark)),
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
