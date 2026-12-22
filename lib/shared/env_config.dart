/// Environment configuration — values injected via --dart-define at build time.
/// Usage: flutter run --dart-define=YOUTUBE_API_KEY=your_key_here
class EnvConfig {
  static const youtubeApiKey = String.fromEnvironment(
    'YOUTUBE_API_KEY',
    defaultValue: '',
  );
}
