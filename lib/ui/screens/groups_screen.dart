import 'package:flutter/material.dart';
import '../app_scope.dart';
import '../festival_controller.dart';
import '../l10n.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/app_card.dart';
import '../widgets/festival_mode_card.dart';
import '../widgets/relay_status.dart';
import '../widgets/update_banner.dart';
import '../update_source.dart';
import 'create_group_screen.dart';
import 'join_group_screen.dart';
import 'radar_screen.dart';
import 'settings_screen.dart';

/// Accueil : mes groupes. Toucher un groupe ouvre directement son radar.
class GroupsScreen extends StatefulWidget {
  /// Injectable pour les tests / captures (sinon le vrai téléphone).
  final FestivalController? festivalController;

  /// Source des mises à jour (défaut : la vraie sur Android, aucune ailleurs).
  final UpdateSource? updates;
  const GroupsScreen({super.key, this.festivalController, this.updates});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  bool _started = false;
  late final UpdateSource? _updates = widget.updates ?? defaultUpdateSource();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Ouvre le lien avec le relais dès l'accueil (et met à jour les membres).
    AppScope.of(context).ensureConnected();
  }

  void _openSettings() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const SettingsScreen()));

  void _create() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const CreateGroupScreen()));

  void _join() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const JoinGroupScreen()));

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.myGroups),
        actions: [
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.tune),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          final groups = repo.groups;
          final status = repo.relayStatus;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              if (status == RelayStatus.notConfigured ||
                  status == RelayStatus.offline)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RelayAlert(status: status, onFix: _openSettings),
                ),
              if (_updates case final updates?) UpdateBanner(source: updates),
              FestivalModeCard(controller: widget.festivalController),
              const SizedBox(height: 18),
              if (groups.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      Icon(Icons.groups_outlined, size: 44, color: p.textMuted),
                      const SizedBox(height: 10),
                      Text(l.noGroupYet,
                          style: TextStyle(color: p.textPrimary, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(l.noGroupHint,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: p.textMuted, fontSize: 14)),
                    ],
                  ),
                ),
              for (final g in groups)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => RadarScreen(
                                groupId: g.id, groupName: g.name))),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: p.raised,
                              borderRadius: BorderRadius.circular(12)),
                          child:
                              Icon(Icons.explore, size: 22, color: p.accentSoft),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.name,
                                  style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600)),
                              Text(
                                  g.memberCount > 1
                                      ? l.memberCount(g.memberCount)
                                      : l.onlyYou,
                                  style: TextStyle(
                                      color: p.textMuted, fontSize: 13)),
                            ],
                          ),
                        ),
                        // Un ralliement est en cours dans ce groupe.
                        if (repo.rally(g.id) != null)
                          Icon(Icons.notifications_active,
                              color: p.accentSoft)
                        else
                          Icon(Icons.chevron_right, color: p.textMuted),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.add),
                      label: Text(l.create),
                      onPressed: _create,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(l.join),
                      onPressed: _join,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
