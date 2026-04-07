import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kingvpn/providers/allowed_apps_provider.dart';
import 'package:provider/provider.dart';

import 'config/themes.dart';
import 'config/routes.dart';
import 'providers/vpn_provider.dart';
import 'providers/server_provider.dart';
import 'providers/settings_provider.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'services/openvpn_service.dart'; // ✅ CHANGED: Using OpenVPNService
import 'screens/splash_screen.dart';

// Global navigator key for navigation from anywhere
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await StorageService.init();
  print('✅ Storage Service initialized');

  // Initialize Notification Service
  NotificationService.init();
  print('✅ Notification Service initialized');

  // ✅ Initialize OpenVPN Service (instead of VPNService)
  final openVpnService = OpenVPNService();
  await openVpnService.initialize();
  print('✅ OpenVPN Service initialized');

  // Set navigator key
  VPNProvider.setNavigatorKey(navigatorKey);
  print('✅ Navigator key set in VPNProvider');

  runApp(const MyVPNApp());
}

class MyVPNApp extends StatefulWidget {
  const MyVPNApp({super.key});

  @override
  State<MyVPNApp> createState() => _MyVPNAppState();
}

class _MyVPNAppState extends State<MyVPNApp> with WidgetsBindingObserver {
  int _lastAppCount = 0;
  bool _isChecking = false;
  Timer? _checkTimer;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startPeriodicAppCheck();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _startPeriodicAppCheck();
    } else if (state == AppLifecycleState.paused) {
      _stopPeriodicAppCheck();
    }
  }

  void _startPeriodicAppCheck() {
    if (_isChecking) return;
    _isChecking = true;
    _checkForAppChanges();
  }

  void _stopPeriodicAppCheck() {
    _isChecking = false;
    _checkTimer?.cancel();
    _checkTimer = null;
  }

  Future<void> _checkForAppChanges() async {
    if (!mounted || !_isChecking) return;

    try {
      AllowedAppsProvider? allowedAppsProvider;

      try {
        allowedAppsProvider = Provider.of<AllowedAppsProvider>(
          context,
          listen: false,
        );
      } catch (e) {
        print('App check: Provider not available yet');
        return;
      }

      if (allowedAppsProvider == null) return;

      if (allowedAppsProvider.totalCount > 0) {
        final currentCount = allowedAppsProvider.totalCount;

        if (_lastAppCount == 0) {
          _lastAppCount = currentCount;
        } else if (currentCount != _lastAppCount) {
          await allowedAppsProvider.refreshApps();
          _lastAppCount = currentCount;

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('📱 Apps list updated'),
                duration: Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    } catch (e) {
      // Silently fail
    }

    if (mounted && _isChecking) {
      _checkTimer = Timer(
        const Duration(seconds: 10),
        () => _checkForAppChanges(),
      );
    }
  }

  @override
  void dispose() {
    _stopPeriodicAppCheck();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VPNProvider()),
        ChangeNotifierProvider(create: (_) => ServerProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(
          create: (_) => AllowedAppsProvider()..loadInstalledApps(),
          lazy: false,
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, _) {
          return MaterialApp(
            title: 'KingVPN',
            debugShowCheckedModeBanner: false,
            navigatorKey: navigatorKey,
            scaffoldMessengerKey: NotificationService.scaffoldKey,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settingsProvider.darkMode
                ? ThemeMode.dark
                : (settingsProvider.selectedTheme == 'system'
                      ? ThemeMode.system
                      : ThemeMode.light),
            onGenerateRoute: AppRoutes.generateRoute,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
