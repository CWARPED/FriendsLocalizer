import 'package:flutter/foundation.dart';

/// Demande d'ouvrir la boussole d'un groupe, pointée sur son rendez-vous :
/// posée quand on touche une notification de ralliement, consommée par le
/// `Gate` dès que l'accueil est affiché. `null` = rien à ouvrir.
final ValueNotifier<String?> openGroupRequest = ValueNotifier<String?>(null);
