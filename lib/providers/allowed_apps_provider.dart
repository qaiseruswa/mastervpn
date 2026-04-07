// lib/providers/allowed_apps_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AppInfo {
  final String packageName;
  final String appName;
  String iconEmoji;
  bool isAllowed;

  AppInfo({
    required this.packageName,
    required this.appName,
    this.iconEmoji = '📱',
    this.isAllowed = true,
  });

  Map<String, dynamic> toJson() => {
    'packageName': packageName,
    'appName': appName,
    'isAllowed': isAllowed,
  };

  factory AppInfo.fromJson(Map<String, dynamic> json) => AppInfo(
    packageName: json['packageName'],
    appName: json['appName'],
    isAllowed: json['isAllowed'] ?? true,
  );
}

class AllowedAppsProvider extends ChangeNotifier {
  List<AppInfo> _allApps = [];
  List<AppInfo> _allowedApps = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedFilter = 'All';
  String _errorMessage = '';

  static const MethodChannel _channel = MethodChannel('com.kingvpn/apps');

  List<AppInfo> get allApps => _allApps;
  List<AppInfo> get allowedApps => _allowedApps;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedFilter => _selectedFilter;
  String get errorMessage => _errorMessage;

  List<AppInfo> get filteredApps {
    var filtered = _allApps.where((app) {
      if (_searchQuery.isNotEmpty) {
        return app.appName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            app.packageName.toLowerCase().contains(_searchQuery.toLowerCase());
      }
      return true;
    }).toList();

    if (_selectedFilter == 'Allowed') {
      filtered = filtered.where((app) => app.isAllowed).toList();
    } else if (_selectedFilter == 'Blocked') {
      filtered = filtered.where((app) => !app.isAllowed).toList();
    }

    filtered.sort((a, b) => a.appName.compareTo(b.appName));
    return filtered;
  }

  int get allowedCount => _allApps.where((app) => app.isAllowed).length;
  int get blockedCount => _allApps.where((app) => !app.isAllowed).length;
  int get totalCount => _allApps.length;

  Future<void> loadInstalledApps() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await _loadSavedPreferences();

      // Try to get real apps from device
      final List<dynamic> apps = await _channel.invokeMethod(
        'getInstalledApps',
      );

      if (apps.isEmpty) {
        _errorMessage = 'No apps found. Please check permissions.';
        _loadSampleApps();
      } else {
        final List<AppInfo> loadedApps = [];

        for (var app in apps) {
          final packageName = app['packageName'] as String;
          final appName = app['appName'] as String;
          final isSystemApp = app['isSystemApp'] as bool? ?? false;

          // Skip system apps to keep list clean
          if (isSystemApp) {
            continue;
          }

          final prefs = await SharedPreferences.getInstance();
          final isAllowed = prefs.getBool('app_allowed_$packageName') ?? true;

          loadedApps.add(
            AppInfo(
              packageName: packageName,
              appName: appName,
              iconEmoji: _getEmojiForApp(appName),
              isAllowed: isAllowed,
            ),
          );
        }

        _allApps = loadedApps;
        _allowedApps = _allApps.where((app) => app.isAllowed).toList();
      }
    } on PlatformException catch (e) {
      _errorMessage = 'Failed to load apps: ${e.message}';
      print('Platform Error: ${e.message}');
      _loadSampleApps();
    } catch (e) {
      _errorMessage = 'Error: $e';
      print('Error loading apps: $e');
      _loadSampleApps();
    }

    _isLoading = false;
    notifyListeners();
  }

  void _loadSampleApps() {
    _allApps = [
      AppInfo(
        packageName: 'com.whatsapp',
        appName: 'WhatsApp',
        iconEmoji: '💬',
        isAllowed: true,
      ),
      AppInfo(
        packageName: 'com.facebook.katana',
        appName: 'Facebook',
        iconEmoji: '📘',
        isAllowed: true,
      ),
      AppInfo(
        packageName: 'com.instagram.android',
        appName: 'Instagram',
        iconEmoji: '📷',
        isAllowed: true,
      ),
      AppInfo(
        packageName: 'com.twitter.android',
        appName: 'Twitter',
        iconEmoji: '🐦',
        isAllowed: true,
      ),
      AppInfo(
        packageName: 'com.youtube.android',
        appName: 'YouTube',
        iconEmoji: '📺',
        isAllowed: true,
      ),
      AppInfo(
        packageName: 'com.spotify.music',
        appName: 'Spotify',
        iconEmoji: '🎵',
        isAllowed: true,
      ),
      AppInfo(
        packageName: 'com.netflix.mediaclient',
        appName: 'Netflix',
        iconEmoji: '🎬',
        isAllowed: true,
      ),
      AppInfo(
        packageName: 'com.tiktok.android',
        appName: 'TikTok',
        iconEmoji: '🎵',
        isAllowed: true,
      ),
    ];
    _allowedApps = _allApps.where((app) => app.isAllowed).toList();
  }

  String _getEmojiForApp(String appName) {
    final name = appName.toLowerCase();
    if (name.contains('whatsapp')) return '💬';
    if (name.contains('facebook')) return '📘';
    if (name.contains('instagram')) return '📷';
    if (name.contains('twitter')) return '🐦';
    if (name.contains('youtube')) return '📺';
    if (name.contains('spotify')) return '🎵';
    if (name.contains('netflix')) return '🎬';
    if (name.contains('tiktok')) return '🎵';
    if (name.contains('chrome')) return '🌐';
    if (name.contains('gmail')) return '📧';
    if (name.contains('maps')) return '🗺️';
    if (name.contains('telegram')) return '✈️';
    if (name.contains('signal')) return '🔒';
    if (name.contains('discord')) return '🎮';
    return '📱';
  }

  Future<void> _loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    // Just initialize
  }

  // ============ MAIN METHODS ============

  Future<void> toggleAppAllowed(AppInfo app) async {
    app.isAllowed = !app.isAllowed;
    _allowedApps = _allApps.where((a) => a.isAllowed).toList();
    await _saveAllowedApps();
    notifyListeners();
  }

  // Select all apps (Allow all)
  Future<void> selectAll() async {
    for (var app in _allApps) {
      app.isAllowed = true;
    }
    _allowedApps = List.from(_allApps);
    await _saveAllowedApps();
    notifyListeners();
  }

  // Select none (Block all)
  Future<void> selectNone() async {
    for (var app in _allApps) {
      app.isAllowed = false;
    }
    _allowedApps = [];
    await _saveAllowedApps();
    notifyListeners();
  }

  // Allow all apps
  Future<void> allowAll() async {
    await selectAll();
  }

  // Block all apps
  Future<void> blockAll() async {
    await selectNone();
  }

  // Allow selected apps
  Future<void> allowSelected(List<AppInfo> apps) async {
    for (var app in apps) {
      app.isAllowed = true;
    }
    _allowedApps = _allApps.where((a) => a.isAllowed).toList();
    await _saveAllowedApps();
    notifyListeners();
  }

  // Block selected apps
  Future<void> blockSelected(List<AppInfo> apps) async {
    for (var app in apps) {
      app.isAllowed = false;
    }
    _allowedApps = _allApps.where((a) => a.isAllowed).toList();
    await _saveAllowedApps();
    notifyListeners();
  }

  // Reset to default (all allowed)
  Future<void> resetToDefault() async {
    await selectAll();
  }

  Future<void> _saveAllowedApps() async {
    final prefs = await SharedPreferences.getInstance();

    for (var app in _allApps) {
      await prefs.setBool('app_allowed_${app.packageName}', app.isAllowed);
    }

    final List<Map<String, dynamic>> allowedAppsData = _allowedApps
        .map(
          (app) => {
            'packageName': app.packageName,
            'appName': app.appName,
            'isAllowed': app.isAllowed,
          },
        )
        .toList();

    await prefs.setString('allowed_apps_list', json.encode(allowedAppsData));
  }

  // ============ UI METHODS ============

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  bool isAppAllowed(String packageName) {
    final app = _allApps.firstWhere(
      (a) => a.packageName == packageName,
      orElse: () => AppInfo(
        packageName: packageName,
        appName: '',
        iconEmoji: '',
        isAllowed: true,
      ),
    );
    return app.isAllowed;
  }

  Future<void> refreshApps() async {
    await loadInstalledApps();
  }
}
