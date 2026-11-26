/// Model holding the branding and timing data for the splash screen.
class SplashModel {
  const SplashModel({
    required this.firstTitle,
    required this.secondTitle,
    required this.tagline,
    required this.durationSeconds,
  });

  final String firstTitle;
  final String secondTitle;
  final String tagline;
  final int durationSeconds;

  static const SplashModel defaultConfig = SplashModel(
    firstTitle: 'Rai ',
    secondTitle: 'Bus',
    tagline: 'Travel Smart, Travel Easy',
    durationSeconds: 3,
  );
}
