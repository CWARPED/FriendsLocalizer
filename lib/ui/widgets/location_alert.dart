import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../l10n.dart';
import '../theme.dart';

/// Ce qui empêche le téléphone de connaître sa position.
enum LocationProblem { gpsOff, denied }

/// État de la localisation du téléphone. Abstrait pour tester sans téléphone.
abstract class LocationAccess {
  /// null = tout va bien.
  Future<LocationProblem?> problem();

  /// Tente de corriger (demande de permission ou réglages du téléphone).
  Future<void> fix(LocationProblem problem);
}

/// Implémentation réelle. ADAPTATEUR DEVICE. Hors téléphone : jamais d'alerte
/// (la position se saisit à la main dans les réglages).
class DeviceLocationAccess implements LocationAccess {
  const DeviceLocationAccess();

  bool get _mobile => Platform.isAndroid || Platform.isIOS;

  @override
  Future<LocationProblem?> problem() async {
    if (!_mobile) return null;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationProblem.gpsOff;
      }
      final p = await Geolocator.checkPermission();
      return p == LocationPermission.whileInUse ||
              p == LocationPermission.always
          ? null
          : LocationProblem.denied;
    } catch (_) {
      return null; // état inconnu : on n'alarme pas à tort
    }
  }

  @override
  Future<void> fix(LocationProblem problem) async {
    if (!_mobile) return;
    if (problem == LocationProblem.gpsOff) {
      await Geolocator.openLocationSettings();
      return;
    }
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    // Refus définitif : Android n'affiche plus la demande, seuls les réglages
    // de l'app permettent de revenir dessus.
    if (p == LocationPermission.deniedForever) await Geolocator.openAppSettings();
  }
}

/// Bandeau affiché sur la boussole seulement quand le téléphone ne peut pas se
/// localiser (GPS éteint ou permission refusée), avec le bouton qui corrige.
/// Invisible sinon.
class LocationAlert extends StatefulWidget {
  final LocationAccess access;

  /// Appelé quand le problème vient d'être levé (pour relancer la recherche).
  final VoidCallback? onResolved;
  const LocationAlert(
      {super.key, this.access = const DeviceLocationAccess(), this.onResolved});

  @override
  State<LocationAlert> createState() => _LocationAlertState();
}

class _LocationAlertState extends State<LocationAlert>
    with WidgetsBindingObserver {
  LocationProblem? _problem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Retour des réglages du téléphone : l'état a pu changer.
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final before = _problem;
    final now = await widget.access.problem();
    if (!mounted) return;
    setState(() => _problem = now);
    if (before != null && now == null) widget.onResolved?.call();
  }

  Future<void> _fix(LocationProblem problem) async {
    await widget.access.fix(problem);
    if (mounted) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final problem = _problem;
    if (problem == null) return const SizedBox.shrink();
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    final gpsOff = problem == LocationProblem.gpsOff;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 6, 4),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.warn),
        ),
        child: Row(
          children: [
            Icon(Icons.location_off, color: p.warn, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(gpsOff ? l.gpsOff : l.locationDenied,
                  style: TextStyle(color: p.textPrimary, fontSize: 14)),
            ),
            TextButton(
              onPressed: () => _fix(problem),
              child: Text(gpsOff ? l.turnOn : l.allow),
            ),
          ],
        ),
      ),
    );
  }
}
