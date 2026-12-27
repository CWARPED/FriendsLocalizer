import 'package:flutter/material.dart';
import '../app/radar.dart';
import 'festival_controller.dart';
import 'theme.dart';
import 'widgets/compass_view.dart';
import 'widgets/festival_mode_card.dart';

/// TUTORIEL DE L'APP — à tenir à jour avec l'app.
///
/// Règle : toute modification visible (nouvel écran, geste, bouton renommé,
/// fonction ajoutée ou retirée) se répercute ICI dans le même commit.
/// Les illustrations réutilisent les vrais widgets de l'app (boussole, carte
/// mode festival) : elles suivent donc le design toutes seules ; seuls les
/// textes sont à relire.
///
/// Augmenter [kTutorialVersion] quand le contenu change assez pour mériter
/// d'être remontré une fois à ceux qui l'ont déjà vu.
const int kTutorialVersion = 1;

class TutorialPage {
  final String title;
  final String body;
  final WidgetBuilder illustration;
  const TutorialPage(
      {required this.title, required this.body, required this.illustration});
}

final List<TutorialPage> tutorialPages = [
  TutorialPage(
    title: 'Suis la flèche',
    body: 'Touche un groupe : la boussole pointe vers ton ami le plus proche, '
        'avec la distance. Touche un autre prénom pour changer d\'ami.',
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
              name: 'Anaïs',
              angleDegrees: 250,
              radiusFraction: 0.8,
              distanceMeters: 340,
              freshnessSeconds: 3),
        ],
      ),
    ),
  ),
  TutorialPage(
    title: 'Invite tes amis',
    body: 'Crée un groupe et montre son QR code. Tes amis le scannent : '
        'ils sont dans le groupe, sans rien régler.',
    illustration: (context) =>
        const _IconArt(icon: Icons.qr_code_2, badge: Icons.group_add),
  ),
  TutorialPage(
    title: 'Reste trouvable',
    body: 'Active le mode festival : tes amis te trouvent même écran éteint. '
        'Si un réglage du téléphone gêne, l\'app te dit lequel.',
    illustration: (context) => const IgnorePointer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [FestivalModeCard(controller: _DemoFestival())],
      ),
    ),
  ),
  TutorialPage(
    title: 'Entre vous seulement',
    body: 'Ta position est chiffrée : seuls les membres du groupe la lisent. '
        'Elle n\'est envoyée que lorsqu\'un ami la demande.',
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

/// Mode festival « tout va bien », pour l'illustration.
class _DemoFestival implements FestivalController {
  const _DemoFestival();
  @override
  Future<FestivalStatus> status() async => const FestivalStatus(on: true);
  @override
  Future<bool> start() async => true;
  @override
  Future<void> stop() async {}
  @override
  Future<void> fixGps() async {}
  @override
  Future<void> fixLocation() async {}
  @override
  Future<void> fixNotifications() async {}
  @override
  Future<void> fixBattery() async {}
}
