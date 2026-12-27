/// Version installée, comparée à la version publiée pour proposer une mise à
/// jour. À TENIR ÉGALE à la ligne `version:` de pubspec.yaml
/// (`test/app/update_test.dart` échoue sinon).
const String kAppVersion = '0.2.2';

/// Numéro de build (le `+N` de pubspec.yaml) : il augmente à chaque version,
/// c'est lui qu'on compare.
const int kAppBuild = 10;
