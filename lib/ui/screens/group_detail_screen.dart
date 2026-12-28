import 'package:flutter/material.dart';
import '../app_scope.dart';
import '../l10n.dart';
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
        title: Text(dialogContext.l10n.leaveGroupQuestion),
        content: Text(dialogContext.l10n.leaveGroupBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.leave),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await AppScope.of(context).leaveGroup(widget.groupId);
    if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
  }

  /// Retirer un membre fantôme (confirmation, puis effet chez tout le groupe).
  Future<void> _remove(GroupMember m) async {
    final repo = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final offline = context.l10n.relayOffline;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.removeMemberQuestion(m.name)),
        content: Text(dialogContext.l10n.removeMemberBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.removeAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (!await repo.removeMember(widget.groupId, m.memberId)) {
      messenger.showSnackBar(SnackBar(content: Text(offline)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final groupId = widget.groupId;
    final repo = AppScope.of(context);
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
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
        final name = group?.name ?? l.groupFallback;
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
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'invite', child: Text(l.viewInvite)),
                  PopupMenuItem(value: 'leave', child: Text(l.leaveGroup)),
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
                      child: Text(l.memberCount(members.length),
                          style: TextStyle(color: p.textMuted, fontSize: 13)),
                    ),
                    for (final m in members)
                      ListTile(
                        leading: FriendDot(m.memberId),
                        title: Text(m.name),
                        trailing: m.memberId == myId
                            ? Text(l.me,
                                style: TextStyle(
                                    color: p.textMuted, fontSize: 13))
                            : IconButton(
                                icon: const Icon(Icons.person_remove_outlined),
                                color: p.textMuted,
                                tooltip: l.removeMember,
                                onPressed: () => _remove(m),
                              ),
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
                      label: Text(l.addMembers),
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
