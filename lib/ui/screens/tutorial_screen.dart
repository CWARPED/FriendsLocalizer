import 'package:flutter/material.dart';
import '../l10n.dart';
import '../theme.dart';
import '../tutorial.dart';

/// Tutoriel : quelques écrans à faire défiler. Affiché une fois après la
/// création du prénom, et rejouable depuis les réglages.
/// Le contenu vit dans `lib/ui/tutorial.dart`.
class TutorialScreen extends StatefulWidget {
  /// Appelé quand l'utilisateur termine ou passe le tutoriel.
  final VoidCallback onDone;
  const TutorialScreen({super.key, required this.onDone});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  bool get _last => _index == tutorialPages.length - 1;

  void _next() {
    if (_last) {
      widget.onDone();
    } else {
      _pages.nextPage(
          duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                // Toujours présent (mise en page stable), invisible à la fin.
                child: Visibility(
                  visible: !_last,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: TextButton(
                      onPressed: widget.onDone, child: Text(l.skip)),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: tutorialPages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final page = tutorialPages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                  maxWidth: 320, maxHeight: 360),
                              child: page.illustration(context),
                            ),
                          ),
                        ),
                        Text(page.title(l),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 26,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        Text(page.body(l),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: p.textMuted, fontSize: 16, height: 1.35)),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < tutorialPages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                        color: i == _index ? p.accentSoft : p.border,
                        borderRadius: BorderRadius.circular(4)),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(_last ? l.letsGo : l.next),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
