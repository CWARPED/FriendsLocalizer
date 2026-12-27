import 'package:flutter/material.dart';
import '../app_scope.dart';
import '../l10n.dart';
import '../theme.dart';
import 'invite_screen.dart';

/// Nouveau groupe : un nom, puis on arrive directement sur son invitation.
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _controller.text.trim();
    if (name.isEmpty || _busy) return;
    setState(() => _busy = true);
    final group = await AppScope.of(context).createGroup(name);
    if (!mounted) return;
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) =>
                InviteScreen(groupId: group.id, groupName: group.name)));
  }

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.newGroup)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.groupName),
              onSubmitted: (_) => _create(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(l.inviteAfterHint,
                  style: TextStyle(color: p.textMuted, fontSize: 13)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                  icon: const Icon(Icons.add),
                  onPressed: _busy ? null : _create,
                  label: Text(l.create)),
            ),
          ],
        ),
      ),
    );
  }
}
