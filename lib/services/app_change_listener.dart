// lib/services/app_change_listener.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/allowed_apps_provider.dart';

class AppChangeListener {
  static bool _isListening = false;
  static int _lastAppCount = 0;
  static BuildContext? _context;

  // MethodChannel for native communication
  static const MethodChannel _channel = MethodChannel('com.kingvpn/apps');

  static void startListening(BuildContext context) {
    if (_isListening) return;

    _context = context;

    try {
      _initNativeListener();
      _startPeriodicCheck();
      _isListening = true;
      print('✅ App change listener started');
    } catch (e) {
      print('❌ Error starting app change listener: $e');
    }
  }

  static void _initNativeListener() {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onAppInstalled':
          final String? packageName = call.arguments['packageName'];
          final String? appName = call.arguments['appName'];
          print('App installed: $appName ($packageName)');
          _refreshAppsList();
          return true;

        case 'onAppUninstalled':
          final String? packageName = call.arguments['packageName'];
          print('App uninstalled: $packageName');
          _refreshAppsList();
          return true;

        default:
          return false;
      }
    });
  }

  static void _startPeriodicCheck() {
    // Check for app changes every 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (_isListening) {
        _checkForAppChanges();
        _startPeriodicCheck();
      }
    });
  }

  static Future<void> _checkForAppChanges() async {
    if (_context == null) return;

    try {
      // Get current installed apps count from native platform
      final List<dynamic> apps = await _channel.invokeMethod(
        'getInstalledApps',
      );
      final int currentCount = apps.length;

      if (_lastAppCount == 0) {
        _lastAppCount = currentCount;
        return;
      }

      if (currentCount != _lastAppCount) {
        _refreshAppsList();
        _lastAppCount = currentCount;
      }
    } catch (e) {
      print('Error checking app changes: $e');
    }
  }

  static Future<void> _refreshAppsList() async {
    if (_context == null) return;

    try {
      final provider = Provider.of<AllowedAppsProvider>(
        _context!,
        listen: false,
      );
      await provider.refreshApps();

      if (_context!.mounted) {
        ScaffoldMessenger.of(_context!).showSnackBar(
          const SnackBar(
            content: Text('📱 Apps list updated'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print('Error refreshing apps: $e');
    }
  }

  static void stopListening() {
    _isListening = false;
    _context = null;
    print('✅ App change listener stopped');
  }
}
