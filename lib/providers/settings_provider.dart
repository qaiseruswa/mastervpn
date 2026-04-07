import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  // Basic Settings
  bool _killSwitch = false;
  bool _autoConnect = false;
  String _selectedProtocol = 'vless';
  bool _darkMode = false;
  bool _notifications = true;

  // Extended Settings
  bool _autoConnectWifi = false;
  bool _dnsLeakProtection = true;
  int _connectionTimeout = 30;
  int _mtuSize = 1500;
  String _language = 'English';
  String _customDNS = '1.1.1.1';
  bool _saveLogs = true;
  bool _isPro = false;
  String _selectedTheme = 'system';

  // ✅ Premium Management - New Fields
  String? _currentPlan; // 'monthly', 'yearly', 'lifetime'
  String? _premiumExpiryDate; // Formatted expiry date
  DateTime? _premiumExpiryDateTime; // Actual DateTime object
  bool _autoRenewal = true;
  String? _lastPaymentMethod;
  double? _lastPaymentAmount;
  DateTime? _purchaseDate;

  // Getters
  bool get killSwitch => _killSwitch;
  bool get autoConnect => _autoConnect;
  String get selectedProtocol => _selectedProtocol;
  bool get darkMode => _darkMode;
  bool get notifications => _notifications;
  bool get autoConnectWifi => _autoConnectWifi;
  bool get dnsLeakProtection => _dnsLeakProtection;
  int get connectionTimeout => _connectionTimeout;
  int get mtuSize => _mtuSize;
  String get language => _language;
  String get customDNS => _customDNS;
  bool get saveLogs => _saveLogs;
  bool get isPro => _isPro;
  String get selectedTheme => _selectedTheme;

  // ✅ Premium Management Getters
  String? get currentPlan => _currentPlan;
  String? get premiumExpiryDate => _premiumExpiryDate;
  DateTime? get premiumExpiryDateTime => _premiumExpiryDateTime;
  bool get autoRenewal => _autoRenewal;
  String? get lastPaymentMethod => _lastPaymentMethod;
  double? get lastPaymentAmount => _lastPaymentAmount;
  DateTime? get purchaseDate => _purchaseDate;

  // ✅ Computed properties
  bool get isLifetime => _currentPlan == 'lifetime';
  bool get isYearly => _currentPlan == 'yearly';
  bool get isMonthly => _currentPlan == 'monthly';
  bool get isExpired {
    if (_premiumExpiryDateTime == null) return true;
    if (isLifetime) return false;
    return DateTime.now().isAfter(_premiumExpiryDateTime!);
  }

  int get daysRemaining {
    if (_premiumExpiryDateTime == null) return 0;
    if (isLifetime) return 99999;
    final remaining = _premiumExpiryDateTime!.difference(DateTime.now()).inDays;
    return remaining > 0 ? remaining : 0;
  }

  String get formattedDaysRemaining {
    if (isLifetime) return 'Lifetime';
    if (daysRemaining == 0) return 'Expired';
    if (daysRemaining == 1) return '1 day left';
    return '$daysRemaining days left';
  }

  String get planDisplayName {
    switch (_currentPlan) {
      case 'monthly':
        return 'Monthly Plan';
      case 'yearly':
        return 'Yearly Plan';
      case 'lifetime':
        return 'Lifetime Plan';
      default:
        return 'Free Plan';
    }
  }

  SettingsProvider() {
    _loadAllSettings();
  }

  Future<void> _loadAllSettings() async {
    try {
      // Basic Settings
      _killSwitch = StorageService.getKillSwitch();
      _autoConnect = StorageService.getAutoConnect();
      _selectedProtocol = StorageService.getSelectedProtocol();
      _darkMode = StorageService.getDarkMode();
      _notifications = StorageService.getNotifications();
      _autoConnectWifi = StorageService.getAutoConnectWifi();
      _dnsLeakProtection = StorageService.getDnsLeakProtection();
      _connectionTimeout = StorageService.getConnectionTimeout();
      _mtuSize = StorageService.getMtuSize();
      _language = StorageService.getLanguage();
      _customDNS = StorageService.getCustomDNS();
      _saveLogs = StorageService.getSaveLogs();
      _isPro = StorageService.getIsPro();
      _selectedTheme = StorageService.getSelectedTheme();

      // ✅ Premium Management Loading
      _currentPlan = await StorageService.getString('current_plan');
      _premiumExpiryDate = await StorageService.getString('premium_expiry');
      _autoRenewal = await StorageService.getBool('auto_renewal') ?? true;
      _lastPaymentMethod = await StorageService.getString(
        'last_payment_method',
      );
      _lastPaymentAmount = await StorageService.getDouble(
        'last_payment_amount',
      );

      // Load expiry DateTime
      final expiryTimestamp = await StorageService.getInt(
        'premium_expiry_timestamp',
      );
      if (expiryTimestamp != null) {
        _premiumExpiryDateTime = DateTime.fromMillisecondsSinceEpoch(
          expiryTimestamp,
        );
      }

      // Load purchase date
      final purchaseTimestamp = await StorageService.getInt(
        'purchase_date_timestamp',
      );
      if (purchaseTimestamp != null) {
        _purchaseDate = DateTime.fromMillisecondsSinceEpoch(purchaseTimestamp);
      }

      notifyListeners();
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  // Basic Setters
  Future<void> setKillSwitch(bool value) async {
    _killSwitch = value;
    await StorageService.setKillSwitch(value);
    notifyListeners();
  }

  Future<void> setAutoConnect(bool value) async {
    _autoConnect = value;
    await StorageService.setAutoConnect(value);
    notifyListeners();
  }

  Future<void> setSelectedProtocol(String protocol) async {
    _selectedProtocol = protocol;
    await StorageService.setSelectedProtocol(protocol);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await StorageService.setDarkMode(value);
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    _notifications = value;
    await StorageService.setNotifications(value);
    notifyListeners();
  }

  // Extended Setters
  Future<void> setAutoConnectWifi(bool value) async {
    _autoConnectWifi = value;
    await StorageService.setAutoConnectWifi(value);
    notifyListeners();
  }

  Future<void> setDnsLeakProtection(bool value) async {
    _dnsLeakProtection = value;
    await StorageService.setDnsLeakProtection(value);
    notifyListeners();
  }

  Future<void> setConnectionTimeout(int value) async {
    _connectionTimeout = value;
    await StorageService.setConnectionTimeout(value);
    notifyListeners();
  }

  Future<void> setMtuSize(int value) async {
    _mtuSize = value;
    await StorageService.setMtuSize(value);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    _language = value;
    await StorageService.setLanguage(value);
    notifyListeners();
  }

  Future<void> setCustomDNS(String value) async {
    _customDNS = value.isEmpty ? '1.1.1.1' : value;
    await StorageService.setCustomDNS(_customDNS);
    notifyListeners();
  }

  Future<void> setSaveLogs(bool value) async {
    _saveLogs = value;
    await StorageService.setSaveLogs(value);
    notifyListeners();
  }

  // Pro Status Setter
  Future<void> setIsPro(bool value) async {
    _isPro = value;
    await StorageService.setIsPro(value);
    notifyListeners();
  }

  // Theme Setter
  Future<void> setSelectedTheme(String value) async {
    _selectedTheme = value;
    await StorageService.setSelectedTheme(value);
    notifyListeners();
  }

  // ✅ Premium Management Setters

  Future<void> setCurrentPlan(String? plan) async {
    _currentPlan = plan;
    if (plan != null) {
      await StorageService.saveString('current_plan', plan);
    } else {
      await StorageService.remove('current_plan');
    }
    notifyListeners();
  }

  Future<void> setPremiumExpiryDate(DateTime expiryDate) async {
    _premiumExpiryDateTime = expiryDate;
    _premiumExpiryDate =
        '${expiryDate.day}/${expiryDate.month}/${expiryDate.year}';
    await StorageService.saveString('premium_expiry', _premiumExpiryDate!);
    await StorageService.saveInt(
      'premium_expiry_timestamp',
      expiryDate.millisecondsSinceEpoch,
    );
    notifyListeners();
  }

  Future<void> setAutoRenewal(bool value) async {
    _autoRenewal = value;
    await StorageService.saveBool('auto_renewal', value);
    notifyListeners();
  }

  Future<void> setLastPaymentMethod(String? method) async {
    _lastPaymentMethod = method;
    if (method != null) {
      await StorageService.saveString('last_payment_method', method);
    } else {
      await StorageService.remove('last_payment_method');
    }
    notifyListeners();
  }

  Future<void> setLastPaymentAmount(double? amount) async {
    _lastPaymentAmount = amount;
    if (amount != null) {
      await StorageService.saveDouble('last_payment_amount', amount);
    } else {
      await StorageService.remove('last_payment_amount');
    }
    notifyListeners();
  }

  Future<void> setPurchaseDate(DateTime date) async {
    _purchaseDate = date;
    await StorageService.saveInt(
      'purchase_date_timestamp',
      date.millisecondsSinceEpoch,
    );
    notifyListeners();
  }

  // ✅ Premium Purchase Method
  Future<void> activatePremium({
    required String planId,
    required double amount,
    required String paymentMethod,
    required int days,
  }) async {
    _isPro = true;
    _currentPlan = planId;
    _lastPaymentMethod = paymentMethod;
    _lastPaymentAmount = amount;
    _purchaseDate = DateTime.now();
    _autoRenewal = planId != 'lifetime';

    // Calculate expiry date
    DateTime expiryDate;
    if (planId == 'lifetime') {
      expiryDate = DateTime.now().add(const Duration(days: 36500)); // 100 years
    } else {
      expiryDate = DateTime.now().add(Duration(days: days));
    }

    await setPremiumExpiryDate(expiryDate);
    await StorageService.setIsPro(true);
    await StorageService.saveString('current_plan', planId);
    await StorageService.saveString('last_payment_method', paymentMethod);
    await StorageService.saveDouble('last_payment_amount', amount);
    await StorageService.saveBool('auto_renewal', _autoRenewal);
    await StorageService.saveInt(
      'purchase_date_timestamp',
      _purchaseDate!.millisecondsSinceEpoch,
    );

    notifyListeners();
  }

  // ✅ Cancel Premium Subscription
  Future<void> cancelPremiumSubscription() async {
    if (_currentPlan == 'lifetime') {
      // Lifetime plans cannot be cancelled
      return;
    }

    _autoRenewal = false;
    await StorageService.saveBool('auto_renewal', false);
    notifyListeners();
  }

  // ✅ Reactivate Premium Subscription
  Future<void> reactivatePremiumSubscription() async {
    if (_currentPlan == 'lifetime') {
      return;
    }

    _autoRenewal = true;
    await StorageService.saveBool('auto_renewal', true);
    notifyListeners();
  }

  // ✅ Downgrade Plan (scheduled for next billing cycle)
  Future<void> scheduleDowngrade(String newPlanId) async {
    if (_currentPlan == 'lifetime') {
      // Lifetime cannot be downgraded
      return;
    }

    await StorageService.saveString('scheduled_downgrade_plan', newPlanId);
    notifyListeners();
  }

  // ✅ Upgrade Plan (immediate)
  Future<void> upgradePlan({
    required String newPlanId,
    required double newAmount,
    required int newDays,
  }) async {
    // Calculate prorated amount (if needed)
    final oldPlanValue = _getPlanValue(_currentPlan);
    final newPlanValue = _getPlanValue(newPlanId);

    double proratedAmount = newAmount;
    if (oldPlanValue > 0 && newPlanValue > oldPlanValue) {
      // Calculate prorated upgrade cost
      final daysLeft = daysRemaining;
      final totalDays = _getPlanDays(_currentPlan);
      final remainingValue = (oldPlanValue / totalDays) * daysLeft;
      proratedAmount = newAmount - remainingValue;
      proratedAmount = proratedAmount > 0 ? proratedAmount : newAmount * 0.5;
    }

    // Activate new plan
    await activatePremium(
      planId: newPlanId,
      amount: proratedAmount,
      paymentMethod: _lastPaymentMethod ?? 'Card',
      days: newDays,
    );

    notifyListeners();
  }

  // ✅ Clear all premium data (when subscription expires or cancelled)
  Future<void> clearPremiumData() async {
    _isPro = false;
    _currentPlan = null;
    _premiumExpiryDate = null;
    _premiumExpiryDateTime = null;
    _autoRenewal = true;
    _lastPaymentMethod = null;
    _lastPaymentAmount = null;
    _purchaseDate = null;

    await StorageService.setIsPro(false);
    await StorageService.remove('current_plan');
    await StorageService.remove('premium_expiry');
    await StorageService.remove('premium_expiry_timestamp');
    await StorageService.remove('last_payment_method');
    await StorageService.remove('last_payment_amount');
    await StorageService.remove('purchase_date_timestamp');
    await StorageService.saveBool('auto_renewal', true);

    notifyListeners();
  }

  // ✅ Check and update expiry status (call this on app start)
  Future<void> checkAndUpdateExpiryStatus() async {
    if (_isPro && !isLifetime && _premiumExpiryDateTime != null) {
      if (DateTime.now().isAfter(_premiumExpiryDateTime!)) {
        // Premium has expired
        if (_autoRenewal) {
          // Auto-renewal is on, try to renew
          await _attemptAutoRenewal();
        } else {
          // Auto-renewal is off, downgrade to free
          await clearPremiumData();
        }
      }
    }
    notifyListeners();
  }

  // ✅ Attempt auto-renewal
  Future<void> _attemptAutoRenewal() async {
    // This would integrate with your payment provider
    // For now, simulate renewal check
    print('Attempting auto-renewal for $_currentPlan plan...');

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 1));

    // Renew the plan
    if (_currentPlan != null) {
      final days = _getPlanDays(_currentPlan);
      final newExpiryDate = DateTime.now().add(Duration(days: days));
      await setPremiumExpiryDate(newExpiryDate);
      print('✅ Auto-renewal successful! New expiry: $newExpiryDate');
    }
  }

  // Helper methods
  double _getPlanValue(String? planId) {
    switch (planId) {
      case 'monthly':
        return 9.99;
      case 'yearly':
        return 59.99;
      case 'lifetime':
        return 149.99;
      default:
        return 0;
    }
  }

  int _getPlanDays(String? planId) {
    switch (planId) {
      case 'monthly':
        return 30;
      case 'yearly':
        return 365;
      case 'lifetime':
        return 36500;
      default:
        return 0;
    }
  }

  String getFormattedTotalDataUsage() {
    return StorageService.getFormattedTotalDataUsage();
  }

  Future<void> clearAllData() async {
    await StorageService.clearAllSettings();
    await clearPremiumData();
    await _loadAllSettings();
    notifyListeners();
  }

  void resetToDefaults() async {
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
    // Don't reset premium status in resetToDefaults
  }

  // Helper method to get actual theme mode
  ThemeMode getThemeMode() {
    if (_selectedTheme == 'dark') {
      return ThemeMode.dark;
    } else if (_selectedTheme == 'light') {
      return ThemeMode.light;
    } else {
      return ThemeMode.system;
    }
  }
}
