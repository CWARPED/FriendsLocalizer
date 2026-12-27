import 'package:flutter/material.dart';
import '../app/radar.dart';
import 'festival_controller.dart';
import 'l10n.dart';
import 'theme.dart';
import 'widgets/compass_view.dart';
import 'widgets/festival_mode_card.dart';

/// TUTORIEL DE L'APP — à tenir à jour avec l'app.
///
/// Règle : toute modification visible (nouvel écran, geste, bouton renommé,
/// fonction ajoutée ou retirée) se répercute ICI dans le même commit.
/// Les illustrations réutilisent les vrais widgets de l'app (boussole, carte
/// « Rester trouvable ») : elles suivent donc le design toutes seules ; seuls les
/// textes sont à relire.
///
/// Augmenter [kTutorialVersion] quand le contenu change assez pour mériter
/// d'être remontré une fois à ceux qui l'ont déjà vu.
const int kTutorialVersion = 2;

class TutorialPage {
  final String Function(AppLocalizations) title;
  final String Function(AppLocalizations) body;
  final WidgetBuilder illustration;
  const TutorialPage(
      {required this.title, required this.body, required this.illustration});
}

/// Les textes sont dans `lib/l10n/app_fr.arb` (clés `tuto1Title`…), traduits
/// dans les autres fichiers `app_*.arb`.
final List<TutorialPage> tutorialPages = [
  TutorialPage(
    title: (l) => l.tuto1Title,
    body: (l) => l.tuto1Body,
    illustration: (context) => const IgnorePointer(
      child: CompassView(
        headingDegrees: 20,
        guidedId: 'tom',
        targets: [
          RadarTarget(
              memberId: 'tom',
              name: 'Tom',
              angleDegrees: 40,
              radiusFraction: 0.6,
              distanceMeters: 120,
              freshnessSeconds: 3),
          RadarTarget(
              memberId: 'ana',
              name: 'Ana',
              angleDegrees: 250,
              radiusFraction: 0.8,
              distanceMeters: 340,
              freshnessSeconds: 3),
        ],
      ),
    ),
  ),
  TutorialPage(
    title: (l) => l.tuto2Title,
    body: (l) => l.tuto2Body,
    illustration: (context) =>
        const _IconArt(icon: Icons.qr_code_2, badge: Icons.group_add),
  ),
  TutorialPage(
    title: (l) => l.tuto3Title,
    body: (l) => l.tuto3Body,
    // La carte a une hauteur fixe : sur petit écran, on la réduit pour
    // qu'elle tienne au-dessus du texte.
    illustration: (context) => const IgnorePointer(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
            width: 320, child: FestivalModeCard(controller: _DemoFestival())),
      ),
    ),
  ),
  TutorialPage(
    title: (l) => l.tuto5Title,
    body: (l) => l.tuto5Body,
    illustration: (context) => IgnorePointer(
      child: CompassView(
        headingDegrees: 20,
        guidedId: kPlaceTargetId,
        targets: [
          const RadarTarget(
              memberId: 'tom',
              name: 'Tom',
              angleDegrees: 250,
              radiusFraction: 0.8,
              distanceMeters: 340,
              freshnessSeconds: 3),
          RadarTarget(
              memberId: kPlaceTargetId,
              name: context.l10n.meetingPoint,
              angleDegrees: 320,
              radiusFraction: 0.6,
              distanceMeters: 85,
              freshnessSeconds: 0,
              isPlace: true),
        ],
      ),
    ),
  ),
  TutorialPage(
    title: (l) => l.tuto4Title,
    body: (l) => l.tuto4Body,
    illustration: (context) =>
        const _IconArt(icon: Icons.lock_outline, badge: Icons.favorite),
  ),
];

/// Grande icône dans un rond, avec une petite pastille.
class _IconArt extends StatelessWidget {
  final IconData icon;
  final IconData badge;
  const _IconArt({required this.icon, required this.badge});

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    return Center(
      child: SizedBox(
        width: 190,
        height: 190,
        child: Stack(
          children: [
            Container(
              decoration:
                  BoxDecoration(color: p.card, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Icon(icon, size: 96, color: p.accentSoft),
            ),
            Positioned(
              right: 4,
              bottom: 4,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                    color: p.accentSoft,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.screen, width: 4)),
                child: Icon(badge, size: 26, color: p.screen),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// « Rester trouvable » quand tout va bien, pour l'illustration.
class _DemoFestival implements FestivalController {
  const _DemoFestival();
  @override
  Future<FestivalStatus> status() async => const FestivalStatus(on: true);
  @override
  Future<bool> start() async => true;
  @override
  Future<void> stop() async {}
  @override
  Future<void> setDuration(int minutes) async {}
  @override
  Future<void> fixGps() async {}
  @override
  Future<void> fixLocation() async {}
  @override
  Future<void> fixNotifications() async {}
  @override
  Future<void> fixBattery() async {}
}
