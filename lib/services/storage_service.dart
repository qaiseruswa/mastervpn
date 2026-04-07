import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  // Keys
  static const String _keyKillSwitch = 'kill_switch';
  static const String _keyAutoConnect = 'auto_connect';
  static const String _keySelectedProtocol = 'selected_protocol';
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyNotifications = 'notifications';
  static const String _keyAutoConnectWifi = 'auto_connect_wifi';
  static const String _keyDnsLeakProtection = 'dns_leak_protection';
  static const String _keyConnectionTimeout = 'connection_timeout';
  static const String _keyMtuSize = 'mtu_size';
  static const String _keyLanguage = 'language';
  static const String _keyCustomDNS = 'custom_dns';
  static const String _keySaveLogs = 'save_logs';
  static const String _keyTotalDataUsage = 'total_data_usage';
  static const String _keyIsPro = 'is_pro';
  static const String _keyLastServerId = 'last_server_id';
  static const String _keySelectedTheme = 'selected_theme';
  static const String _keyBypassLAN = 'bypass_lan';
  static const String _keyVpnAccelerator = 'vpn_accelerator';
  static const String _keyCompressData = 'compress_data';

  // New Keys for additional features
  static const String _keyRealIp = 'real_ip';
  static const String _keyLastConnectedServer = 'last_connected_server';
  static const String _keyTotalConnections = 'total_connections';
  static const String _keyTotalTimeConnected = 'total_time_connected';
  static const String _keyAppOpenedCount = 'app_opened_count';
  static const String _keyFirstLaunch = 'first_launch';

  // ✅ Premium Management Keys
  static const String _keyCurrentPlan = 'current_plan';
  static const String _keyPremiumExpiryDate = 'premium_expiry';
  static const String _keyPremiumExpiryTimestamp = 'premium_expiry_timestamp';
  static const String _keyAutoRenewal = 'auto_renewal';
  static const String _keyLastPaymentMethod = 'last_payment_method';
  static const String _keyLastPaymentAmount = 'last_payment_amount';
  static const String _keyPurchaseDateTimestamp = 'purchase_date_timestamp';
  static const String _keyScheduledDowngradePlan = 'scheduled_downgrade_plan';
  static const String _keyTrialUsed = 'trial_used';
  static const String _keyTrialStartDate = 'trial_start_date';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ✅ ==================== GENERIC GETTERS (ADD THESE) ====================

  static Future<String?> getString(String key) async {
    return _prefs.getString(key);
  }

  static Future<bool?> getBool(String key) async {
    return _prefs.getBool(key);
  }

  static Future<int?> getInt(String key) async {
    return _prefs.getInt(key);
  }

  static Future<double?> getDouble(String key) async {
    return _prefs.getDouble(key);
  }

  // ✅ ==================== GENERIC SETTERS ====================

  static Future<bool> saveString(String key, String value) async {
    return await _prefs.setString(key, value);
  }

  static Future<bool> saveBool(String key, bool value) async {
    return await _prefs.setBool(key, value);
  }

  static Future<bool> saveInt(String key, int value) async {
    return await _prefs.setInt(key, value);
  }

  static Future<bool> saveDouble(String key, double value) async {
    return await _prefs.setDouble(key, value);
  }

  static Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }

  // ==================== BASIC GETTERS ====================

  static bool getKillSwitch() {
    return _prefs.getBool(_keyKillSwitch) ?? false;
  }

  static bool getAutoConnect() {
    return _prefs.getBool(_keyAutoConnect) ?? false;
  }

  static String getSelectedProtocol() {
    return _prefs.getString(_keySelectedProtocol) ?? 'vless';
  }

  static bool getDarkMode() {
    return _prefs.getBool(_keyDarkMode) ?? false;
  }

  static bool getNotifications() {
    return _prefs.getBool(_keyNotifications) ?? true;
  }

  // ==================== EXTENDED GETTERS ====================

  static bool getAutoConnectWifi() {
    return _prefs.getBool(_keyAutoConnectWifi) ?? false;
  }

  static bool getDnsLeakProtection() {
    return _prefs.getBool(_keyDnsLeakProtection) ?? true;
  }

  static int getConnectionTimeout() {
    return _prefs.getInt(_keyConnectionTimeout) ?? 30;
  }

  static int getMtuSize() {
    return _prefs.getInt(_keyMtuSize) ?? 1500;
  }

  static String getLanguage() {
    return _prefs.getString(_keyLanguage) ?? 'English';
  }

  static String getCustomDNS() {
    return _prefs.getString(_keyCustomDNS) ?? '1.1.1.1';
  }

  static bool getSaveLogs() {
    return _prefs.getBool(_keySaveLogs) ?? true;
  }

  // ==================== THEME METHODS ====================

  static String getSelectedTheme() {
    return _prefs.getString(_keySelectedTheme) ?? 'system';
  }

  static Future<void> setSelectedTheme(String value) async {
    await _prefs.setString(_keySelectedTheme, value);
  }

  // ==================== BYPASS LAN METHODS ====================

  static bool getBypassLAN() {
    return _prefs.getBool(_keyBypassLAN) ?? true;
  }

  static Future<void> setBypassLAN(bool value) async {
    await _prefs.setBool(_keyBypassLAN, value);
  }

  // ==================== VPN ACCELERATOR METHODS ====================

  static bool getVpnAccelerator() {
    return _prefs.getBool(_keyVpnAccelerator) ?? true;
  }

  static Future<void> setVpnAccelerator(bool value) async {
    await _prefs.setBool(_keyVpnAccelerator, value);
  }

  // ==================== COMPRESS DATA METHODS ====================

  static bool getCompressData() {
    return _prefs.getBool(_keyCompressData) ?? false;
  }

  static Future<void> setCompressData(bool value) async {
    await _prefs.setBool(_keyCompressData, value);
  }

  // ==================== LAST SERVER ID METHODS ====================

  static String? getLastServerId() {
    return _prefs.getString(_keyLastServerId);
  }

  static Future<void> setLastServerId(String value) async {
    await _prefs.setString(_keyLastServerId, value);
  }

  // ==================== LAST CONNECTED SERVER ====================

  static String? getLastConnectedServer() {
    return _prefs.getString(_keyLastConnectedServer);
  }

  static Future<void> setLastConnectedServer(String value) async {
    await _prefs.setString(_keyLastConnectedServer, value);
  }

  // ==================== BASIC SETTERS ====================

  static Future<void> setKillSwitch(bool value) async {
    await _prefs.setBool(_keyKillSwitch, value);
  }

  static Future<void> setAutoConnect(bool value) async {
    await _prefs.setBool(_keyAutoConnect, value);
  }

  static Future<void> setSelectedProtocol(String value) async {
    await _prefs.setString(_keySelectedProtocol, value);
  }

  static Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(_keyDarkMode, value);
  }

  static Future<void> setNotifications(bool value) async {
    await _prefs.setBool(_keyNotifications, value);
  }

  // ==================== EXTENDED SETTERS ====================

  static Future<void> setAutoConnectWifi(bool value) async {
    await _prefs.setBool(_keyAutoConnectWifi, value);
  }

  static Future<void> setDnsLeakProtection(bool value) async {
    await _prefs.setBool(_keyDnsLeakProtection, value);
  }

  static Future<void> setConnectionTimeout(int value) async {
    await _prefs.setInt(_keyConnectionTimeout, value);
  }

  static Future<void> setMtuSize(int value) async {
    await _prefs.setInt(_keyMtuSize, value);
  }

  static Future<void> setLanguage(String value) async {
    await _prefs.setString(_keyLanguage, value);
  }

  static Future<void> setCustomDNS(String value) async {
    await _prefs.setString(_keyCustomDNS, value);
  }

  static Future<void> setSaveLogs(bool value) async {
    await _prefs.setBool(_keySaveLogs, value);
  }

  // ==================== DATA USAGE METHODS ====================

  static int getTotalDataUsage() {
    return _prefs.getInt(_keyTotalDataUsage) ?? 0;
  }

  static Future<void> addDataUsage(int bytes) async {
    int current = getTotalDataUsage();
    await _prefs.setInt(_keyTotalDataUsage, current + bytes);
  }

  static Future<void> setTotalDataUsage(int bytes) async {
    await _prefs.setInt(_keyTotalDataUsage, bytes);
  }

  static String getFormattedTotalDataUsage() {
    int bytes = getTotalDataUsage();

    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  // ==================== PRO STATUS ====================

  static bool getIsPro() {
    return _prefs.getBool(_keyIsPro) ?? false;
  }

  static Future<void> setIsPro(bool value) async {
    await _prefs.setBool(_keyIsPro, value);
  }

  // ==================== REAL IP METHODS ====================

  static String? getRealIp() {
    return _prefs.getString(_keyRealIp);
  }

  static Future<void> setRealIp(String ip) async {
    await _prefs.setString(_keyRealIp, ip);
  }

  // ==================== CONNECTION STATISTICS ====================

  static int getTotalConnections() {
    return _prefs.getInt(_keyTotalConnections) ?? 0;
  }

  static Future<void> incrementTotalConnections() async {
    int current = getTotalConnections();
    await _prefs.setInt(_keyTotalConnections, current + 1);
  }

  static int getTotalTimeConnected() {
    return _prefs.getInt(_keyTotalTimeConnected) ?? 0;
  }

  static Future<void> addTotalTimeConnected(int seconds) async {
    int current = getTotalTimeConnected();
    await _prefs.setInt(_keyTotalTimeConnected, current + seconds);
  }

  static String getFormattedTotalTimeConnected() {
    int seconds = getTotalTimeConnected();
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '$hours hr ${minutes} min';
    } else if (minutes > 0) {
      return '$minutes min';
    } else {
      return '$seconds sec';
    }
  }

  // ==================== APP STATISTICS ====================

  static int getAppOpenedCount() {
    return _prefs.getInt(_keyAppOpenedCount) ?? 0;
  }

  static Future<void> incrementAppOpenedCount() async {
    int current = getAppOpenedCount();
    await _prefs.setInt(_keyAppOpenedCount, current + 1);
  }

  static bool isFirstLaunch() {
    return _prefs.getBool(_keyFirstLaunch) ?? true;
  }

  static Future<void> setFirstLaunchDone() async {
    await _prefs.setBool(_keyFirstLaunch, false);
  }

  // ✅ ==================== PREMIUM MANAGEMENT GETTERS ====================

  static String? getCurrentPlan() {
    return _prefs.getString(_keyCurrentPlan);
  }

  static String? getPremiumExpiryDate() {
    return _prefs.getString(_keyPremiumExpiryDate);
  }

  static int? getPremiumExpiryTimestamp() {
    return _prefs.getInt(_keyPremiumExpiryTimestamp);
  }

  static bool getAutoRenewal() {
    return _prefs.getBool(_keyAutoRenewal) ?? true;
  }

  static String? getLastPaymentMethod() {
    return _prefs.getString(_keyLastPaymentMethod);
  }

  static double? getLastPaymentAmount() {
    return _prefs.getDouble(_keyLastPaymentAmount);
  }

  static int? getPurchaseDateTimestamp() {
    return _prefs.getInt(_keyPurchaseDateTimestamp);
  }

  static String? getScheduledDowngradePlan() {
    return _prefs.getString(_keyScheduledDowngradePlan);
  }

  static bool getTrialUsed() {
    return _prefs.getBool(_keyTrialUsed) ?? false;
  }

  static int? getTrialStartDate() {
    return _prefs.getInt(_keyTrialStartDate);
  }

  // ✅ ==================== PREMIUM MANAGEMENT SETTERS ====================

  static Future<void> setCurrentPlan(String? plan) async {
    if (plan != null) {
      await _prefs.setString(_keyCurrentPlan, plan);
    } else {
      await _prefs.remove(_keyCurrentPlan);
    }
  }

  static Future<void> setPremiumExpiryDate(String? date) async {
    if (date != null) {
      await _prefs.setString(_keyPremiumExpiryDate, date);
    } else {
      await _prefs.remove(_keyPremiumExpiryDate);
    }
  }

  static Future<void> setPremiumExpiryTimestamp(int? timestamp) async {
    if (timestamp != null) {
      await _prefs.setInt(_keyPremiumExpiryTimestamp, timestamp);
    } else {
      await _prefs.remove(_keyPremiumExpiryTimestamp);
    }
  }

  static Future<void> setAutoRenewal(bool value) async {
    await _prefs.setBool(_keyAutoRenewal, value);
  }

  static Future<void> setLastPaymentMethod(String? method) async {
    if (method != null) {
      await _prefs.setString(_keyLastPaymentMethod, method);
    } else {
      await _prefs.remove(_keyLastPaymentMethod);
    }
  }

  static Future<void> setLastPaymentAmount(double? amount) async {
    if (amount != null) {
      await _prefs.setDouble(_keyLastPaymentAmount, amount);
    } else {
      await _prefs.remove(_keyLastPaymentAmount);
    }
  }

  static Future<void> setPurchaseDateTimestamp(int? timestamp) async {
    if (timestamp != null) {
      await _prefs.setInt(_keyPurchaseDateTimestamp, timestamp);
    } else {
      await _prefs.remove(_keyPurchaseDateTimestamp);
    }
  }

  static Future<void> setScheduledDowngradePlan(String? plan) async {
    if (plan != null) {
      await _prefs.setString(_keyScheduledDowngradePlan, plan);
    } else {
      await _prefs.remove(_keyScheduledDowngradePlan);
    }
  }

  static Future<void> setTrialUsed(bool value) async {
    await _prefs.setBool(_keyTrialUsed, value);
  }

  static Future<void> setTrialStartDate(int? timestamp) async {
    if (timestamp != null) {
      await _prefs.setInt(_keyTrialStartDate, timestamp);
    } else {
      await _prefs.remove(_keyTrialStartDate);
    }
  }

  // ✅ ==================== PREMIUM HELPER METHODS ====================

  static bool isPremiumValid() {
    final isPro = getIsPro();
    if (!isPro) return false;

    final plan = getCurrentPlan();
    if (plan == 'lifetime') return true;

    final expiryTimestamp = getPremiumExpiryTimestamp();
    if (expiryTimestamp == null) return false;

    final expiryDate = DateTime.fromMillisecondsSinceEpoch(expiryTimestamp);
    return DateTime.now().isBefore(expiryDate);
  }

  static int getDaysRemaining() {
    final plan = getCurrentPlan();
    if (plan == 'lifetime') return 99999;

    final expiryTimestamp = getPremiumExpiryTimestamp();
    if (expiryTimestamp == null) return 0;

    final expiryDate = DateTime.fromMillisecondsSinceEpoch(expiryTimestamp);
    final remaining = expiryDate.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }

  static Future<void> clearPremiumData() async {
    await setIsPro(false);
    await setCurrentPlan(null);
    await setPremiumExpiryDate(null);
    await setPremiumExpiryTimestamp(null);
    await setAutoRenewal(true);
    await setLastPaymentMethod(null);
    await setLastPaymentAmount(null);
    await setPurchaseDateTimestamp(null);
    await setScheduledDowngradePlan(null);
  }

  // ==================== CLEAR METHODS ====================

  static Future<void> clearAllSettings() async {
    await _prefs.clear();
  }

  static Future<void> clearAll() async {
    await _prefs.clear();
  }

  static Future<void> clearDataUsage() async {
    await setTotalDataUsage(0);
  }

  static Future<void> clearConnectionStats() async {
    await _prefs.remove(_keyTotalConnections);
    await _prefs.remove(_keyTotalTimeConnected);
  }

  // ==================== RESET TO DEFAULTS ====================

  static Future<void> resetToDefaults() async {
    await setKillSwitch(false);
    await setAutoConnect(false);
    await setSelectedProtocol('vless');
    await setDarkMode(false);
    await setNotifications(true);
    await setAutoConnectWifi(false);
    await setDnsLeakProtection(true);
    await setConnectionTimeout(30);
    await setMtuSize(1500);
    await setLanguage('English');
    await setCustomDNS('1.1.1.1');
    await setSaveLogs(true);
    await setSelectedTheme('system');
    await setBypassLAN(true);
    await setVpnAccelerator(true);
    await setCompressData(false);
    await setTotalDataUsage(0);
  }

  // ==================== CHECK IF ANY SETTINGS EXIST ====================

  static bool hasAnySettings() {
    return _prefs.containsKey(_keyKillSwitch) ||
        _prefs.containsKey(_keyAutoConnect) ||
        _prefs.containsKey(_keyDarkMode);
  }

  // ==================== EXPORT/IMPORT SETTINGS ====================

  static Map<String, dynamic> exportSettings() {
    return {
      'killSwitch': getKillSwitch(),
      'autoConnect': getAutoConnect(),
      'selectedProtocol': getSelectedProtocol(),
      'darkMode': getDarkMode(),
      'notifications': getNotifications(),
      'autoConnectWifi': getAutoConnectWifi(),
      'dnsLeakProtection': getDnsLeakProtection(),
      'connectionTimeout': getConnectionTimeout(),
      'mtuSize': getMtuSize(),
      'language': getLanguage(),
      'customDNS': getCustomDNS(),
      'saveLogs': getSaveLogs(),
      'selectedTheme': getSelectedTheme(),
      'bypassLAN': getBypassLAN(),
      'vpnAccelerator': getVpnAccelerator(),
      'compressData': getCompressData(),
      'currentPlan': getCurrentPlan(),
      'autoRenewal': getAutoRenewal(),
    };
  }

  static Future<void> importSettings(Map<String, dynamic> settings) async {
    if (settings.containsKey('killSwitch'))
      await setKillSwitch(settings['killSwitch']);
    if (settings.containsKey('autoConnect'))
      await setAutoConnect(settings['autoConnect']);
    if (settings.containsKey('selectedProtocol'))
      await setSelectedProtocol(settings['selectedProtocol']);
    if (settings.containsKey('darkMode'))
      await setDarkMode(settings['darkMode']);
    if (settings.containsKey('notifications'))
      await setNotifications(settings['notifications']);
    if (settings.containsKey('autoConnectWifi'))
      await setAutoConnectWifi(settings['autoConnectWifi']);
    if (settings.containsKey('dnsLeakProtection'))
      await setDnsLeakProtection(settings['dnsLeakProtection']);
    if (settings.containsKey('connectionTimeout'))
      await setConnectionTimeout(settings['connectionTimeout']);
    if (settings.containsKey('mtuSize')) await setMtuSize(settings['mtuSize']);
    if (settings.containsKey('language'))
      await setLanguage(settings['language']);
    if (settings.containsKey('customDNS'))
      await setCustomDNS(settings['customDNS']);
    if (settings.containsKey('saveLogs'))
      await setSaveLogs(settings['saveLogs']);
    if (settings.containsKey('selectedTheme'))
      await setSelectedTheme(settings['selectedTheme']);
    if (settings.containsKey('bypassLAN'))
      await setBypassLAN(settings['bypassLAN']);
    if (settings.containsKey('vpnAccelerator'))
      await setVpnAccelerator(settings['vpnAccelerator']);
    if (settings.containsKey('compressData'))
      await setCompressData(settings['compressData']);
    if (settings.containsKey('currentPlan') && settings['currentPlan'] != null)
      await setCurrentPlan(settings['currentPlan']);
    if (settings.containsKey('autoRenewal'))
      await setAutoRenewal(settings['autoRenewal']);
  }
}
