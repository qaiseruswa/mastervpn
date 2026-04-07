class Constants {
  // App Info
  static const String appName = 'Turbo VPN';
  static const String packageName = 'com.turbovpn.app';

  // URLs
  static const String websiteUrl = 'https://turbovpn.com';
  static const String privacyUrl = '$websiteUrl/privacy';
  static const String termsUrl = '$websiteUrl/terms';
  static const String supportUrl = '$websiteUrl/support';

  // Animations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration splashDuration = Duration(seconds: 2);

  // Limits
  static const int maxFreeServers = 5;
  static const int maxFreeDataGB = 10;

  // Messages
  static const String connectionSuccess = 'VPN Connected Successfully';
  static const String connectionFailed = 'Failed to Connect VPN';
  static const String connectionDisconnected = 'VPN Disconnected';
}
