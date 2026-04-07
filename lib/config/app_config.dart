// class AppConfig {
//   static const String appName = 'Turbo VPN';
//   static const String version = '1.0.0';

//   // API Endpoints (Free VPN Gate API)
//   static const String apiBaseUrl = 'https://www.vpngate.net/api/iphone/';

//   // Timeouts
//   static const int connectionTimeout = 30;
//   static const int pingTimeout = 5;

//   // Shared Preferences Keys
//   static const String keyKillSwitch = 'kill_switch';
//   static const String keyAutoConnect = 'auto_connect';
//   static const String keySelectedProtocol = 'selected_protocol';
//   static const String keyLastServerId = 'last_server_id';
//   static const String keyDataUsage = 'data_usage';
//   static const String keyIsPro = 'is_pro';
//   static const String keyDarkMode = 'dark_mode'; // ✅ Added
//   static const String keyNotifications = 'notifications'; // ✅ Added
//   static const String keySaveDataLogs = 'save_data_logs'; // ✅ Added
//   static const String keyFirstLaunch = 'first_launch'; // ✅ Added

//   // VPN Settings
//   static const List<String> supportedProtocols = [
//     'VMESS',
//     'VLESS',
//     'Trojan',
//     'Shadowsocks',
//   ];
//   static const int defaultPort = 443;

//   // Subscription Plans
//   static const List<Map<String, dynamic>> subscriptionPlans = [
//     {'name': 'Monthly', 'price': '\$9.99', 'days': 30, 'save': 0},
//     {'name': 'Yearly', 'price': '\$59.99', 'days': 365, 'save': 50},
//     {'name': 'Lifetime', 'price': '\$99.99', 'days': 36500, 'save': 70},
//   ];
// }

class AppConfig {
  static const String appName = 'KingVPN';
  static const String version = '1.0.0';
  static const String buildNumber = '1'; // ✅ Added buildNumber

  // API Endpoints (Free VPN Gate API)
  static const String apiBaseUrl = 'https://www.vpngate.net/api/iphone/';

  // Timeouts
  static const int connectionTimeout = 30;
  static const int pingTimeout = 5;

  // Shared Preferences Keys
  static const String keyKillSwitch = 'kill_switch';
  static const String keyAutoConnect = 'auto_connect';
  static const String keySelectedProtocol = 'selected_protocol';
  static const String keyLastServerId = 'last_server_id';
  static const String keyDataUsage = 'data_usage';
  static const String keyIsPro = 'is_pro';
  static const String keyDarkMode = 'dark_mode';
  static const String keyNotifications = 'notifications';
  static const String keySaveDataLogs = 'save_data_logs';
  static const String keyFirstLaunch = 'first_launch';

  // Extended Settings Keys
  static const String keyAutoConnectWifi = 'auto_connect_wifi';
  static const String keyDnsLeakProtection = 'dns_leak_protection';
  static const String keyConnectionTimeout = 'connection_timeout';
  static const String keyMtuSize = 'mtu_size';
  static const String keyLanguage = 'language';
  static const String keyCustomDNS = 'custom_dns';
  static const String keySaveLogs = 'save_logs';
  static const String keyBypassLAN = 'bypass_lan';
  static const String keySelectedTheme = 'selected_theme';
  static const String keyVpnAccelerator = 'vpn_accelerator';
  static const String keyCompressData = 'compress_data';

  // VPN Settings
  static const List<String> supportedProtocols = [
    'vless',
    'vmess',
    'trojan',
    'shadowsocks',
  ];

  static const int defaultPort = 443;

  // Subscription Plans
  static const List<Map<String, dynamic>> subscriptionPlans = [
    {'name': 'Monthly', 'price': '\$9.99', 'days': 30, 'save': 0},
    {'name': 'Yearly', 'price': '\$59.99', 'days': 365, 'save': 50},
    {'name': 'Lifetime', 'price': '\$99.99', 'days': 36500, 'save': 70},
  ];

  // Helper method to get full version string
  static String getFullVersion() {
    return '$version+$buildNumber';
  }
}
