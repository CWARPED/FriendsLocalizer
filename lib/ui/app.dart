import 'package:flutter/material.dart';
import 'app_scope.dart';
import 'deep_link.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'join_flow.dart';
import 'l10n.dart';
import 'models.dart';
import 'theme.dart';
import 'tutorial.dart';
import 'screens/tutorial_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/groups_screen.dart';

/// Racine de l'app. Le [Gate] choisit onboarding vs accueil selon l'identité.
class FriendsApp extends StatelessWidget {
  const FriendsApp({super.key});

  ThemeMode _modeFromChoice(AppThemeChoice c) => switch (c) {
        AppThemeChoice.auto => ThemeMode.system,
        AppThemeChoice.light => ThemeMode.light,
        AppThemeChoice.dark => ThemeMode.dark,
      };

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        return MaterialApp(
          title: 'FriendsLocalizer',
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: _modeFromChoice(repo.settings.themeMode),
          debugShowCheckedModeBanner: false,
          // Langue du téléphone si on la traduit, sinon anglais.
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          localeListResolutionCallback: resolveAppLocale,
          home: const Gate(),
        );
      },
    );
  }
}

class Gate extends StatefulWidget {
  const Gate({super.key});

  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> with WidgetsBindingObserver {
  String? _pendingLink; // lien d'invitation reçu, pas encore traité
  bool _handling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    DeepLinks.listen(_onLink);
    DeepLinks.initial().then((l) {
      if (l != null) _onLink(l);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Économie de batterie : écran quitté = lien coupé (le mode festival garde
  /// le sien, dans son service) ; retour à l'écran = lien rétabli.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final repo = AppScope.of(context);
    if (state == AppLifecycleState.paused) {
      repo.suspend();
    } else if (state == AppLifecycleState.resumed) {
      repo.ensureConnected();
    }
  }

  void _onLink(String link) {
    _pendingLink = link;
    WidgetsBinding.instance.addPostFrameCallback((_) => _processLink());
  }

  /// Traite le lien en attente dès qu'une identité existe (sinon il attend la
  /// fin de l'onboarding).
  Future<void> _processLink() async {
    if (!mounted || _handling) return;
    final link = _pendingLink;
    final repo = AppScope.of(context);
    if (link == null || repo.identity == null) return;
    _pendingLink = null;
    _handling = true;
    final messenger = ScaffoldMessenger.of(context);
    final joinedText = context.l10n.groupJoined;
    final joined = await confirmAndJoin(context, repo, link);
    _handling = false;
    if (joined != null) {
      messenger.showSnackBar(SnackBar(content: Text(joinedText)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppScope.of(context);
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        if (repo.identity == null) return const OnboardingScreen();
        // Première fois (ou tutoriel mis à jour) : on le montre avant l'accueil.
        if (repo.settings.tutorialSeen < kTutorialVersion) {
          return TutorialScreen(
            onDone: () => repo.updateSettings(
                repo.settings.copyWith(tutorialSeen: kTutorialVersion)),
          );
        }
        if (_pendingLink != null) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _processLink());
        }
        return const GroupsScreen();
      },
    );
  }
}
