import 'package:flutter/material.dart';
import '../app/onboarding.dart';
import '../net/url.dart';
import 'app_repository.dart';
import 'l10n.dart';

/// Demande confirmation puis rejoint le groupe de l'invitation [raw] (lien,
/// QR ou texte collé). Chemin unique pour le scan, le collage et le lien ouvert
/// depuis une autre app. Renvoie l'identifiant du groupe rejoint, ou `null`
/// (invitation invalide ou annulée).
Future<String?> confirmAndJoin(
    BuildContext context, AppRepository repo, String raw) async {
  final payload = extractInvitePayload(raw);
  final invite = tryDecodeInvite(payload);
  if (invite == null) return null;

  final inviteRelay = normalizeRelayUrl(invite.relayUrl);
  final mine = repo.settings.serverUrl;
  // Un groupe ne vit que sur son relais : si le mien est différent, rejoindre
  // implique d'en changer.
  final switchesRelay = isRelayConfigured(inviteRelay) &&
      isRelayConfigured(mine) &&
      inviteRelay != mine;

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l10n.joinConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(invite.groupName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(ctx.l10n.invitedBy(invite.creatorName)),
          if (switchesRelay) ...[
            const SizedBox(height: 12),
            Text(ctx.l10n.otherRelayWarning),
          ],
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.cancel)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.join)),
      ],
    ),
  );
  if (ok != true) return null;
  await repo.joinFromInvite(payload, adoptRelay: true);
  return invite.groupId;
}
