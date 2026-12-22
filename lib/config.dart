class AppConfig {
  static const String rawApiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:8001',
  );

  static String get apiUrl {
    if (rawApiUrl.endsWith('/')) {
      return rawApiUrl.substring(0, rawApiUrl.length - 1);
    }
    return rawApiUrl;
  }

  static const String userId = 'demo';

  static const List<String> categories = [
    'top',
    'bottom',
    'dress',
    'shoes',
    'bag',
    'accessory',
  ];

  static const Duration defaultTimeout = Duration(seconds: 15);
  static const Duration longTimeout = Duration(seconds: 60);

  static String imageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return '$apiUrl$normalizedPath';
  }
}
