import 'package:flutter/material.dart';
import '../app_scope.dart';
import '../l10n.dart';
import '../theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    await AppScope.of(context).createIdentity(name);
  }

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Image.asset('assets/logo.png',
                  width: 112, height: 112, semanticLabel: 'FriendsLocalizer'),
              const SizedBox(height: 16),
              Text('FriendsLocalizer',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(l.appTagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textMuted, fontSize: 15)),
              const SizedBox(height: 4),
              Text(l.privacyLine,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textMuted, fontSize: 13)),
              const Spacer(),
              TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.yourName),
                onSubmitted: (_) => _continue(),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                    onPressed: _continue, child: Text(l.start)),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
