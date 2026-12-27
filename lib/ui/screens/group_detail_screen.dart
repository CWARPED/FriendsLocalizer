import 'package:flutter/material.dart';
import '../app_scope.dart';
import '../models.dart';
import '../theme.dart';
import 'invite_screen.dart';
import '../widgets/friend_dot.dart';

/// Membres d'un groupe + inviter / quitter. Ouvert depuis le radar.
class GroupDetailScreen extends StatefulWidget {
  final String groupId;
  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  bool _refreshed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_refreshed) return;
    _refreshed = true;
    // Récupère la liste des membres à jour dès l'ouverture.
    AppScope.of(context).refreshGroups();
  }

  void _invite(String name) => Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) =>
              InviteScreen(groupId: widget.groupId, groupName: name)));

  Future<void> _leave() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Quitter le groupe ?'),
        content: const Text('Tes amis ne pourront plus te localiser ici.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await AppScope.of(context).leaveGroup(widget.groupId);
    if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final groupId = widget.groupId;
    final repo = AppScope.of(context);
    final p = Theme.of(context).extension<AppPalette>()!;
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        GroupSummary? group;
        for (final g in repo.groups) {
          if (g.id == groupId) {
            group = g;
            break;
          }
        }
        final name = group?.name ?? 'Groupe';
        final members = repo.members(groupId);
        final myId = repo.identity?.memberId;
        return Scaffold(
          appBar: AppBar(
            title: Text(name),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'invite') _invite(name);
                  if (value == 'leave') _leave();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: 'invite', child: Text('Voir l\'invitation')),
                  PopupMenuItem(
                      value: 'leave', child: Text('Quitter le groupe')),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text('${members.length} membres',
                          style: TextStyle(color: p.textMuted, fontSize: 13)),
                    ),
                    for (final m in members)
                      ListTile(
                        leading: FriendDot(m.memberId),
                        title: Text(m.name),
                        trailing: m.memberId == myId
                            ? Text('moi',
                                style: TextStyle(
                                    color: p.textMuted, fontSize: 13))
                            : null,
                      ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.person_add_alt),
                      label: const Text('Ajouter des membres'),
                      onPressed: () => _invite(name),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
