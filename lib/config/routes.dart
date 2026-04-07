import 'package:flutter/material.dart';
import 'package:kingvpn/screens/setting_screen.dart';
import 'package:kingvpn/screens/subscription_screen.dart';
import 'package:kingvpn/screens/home_screen.dart';
import 'package:kingvpn/screens/server_screen.dart';
import 'package:kingvpn/screens/profile_screen.dart';
import 'package:kingvpn/screens/support_screen.dart';
import 'package:kingvpn/screens/privacy_policy_screen.dart';
import 'package:kingvpn/screens/terms_screen.dart';
import 'package:kingvpn/screens/splash_screen.dart';
import 'package:kingvpn/screens/allowed_apps_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String servers = '/servers';
  static const String settings = '/settings';
  static const String subscription = '/subscription';
  static const String profile = '/profile';
  static const String support = '/support';
  static const String privacy = '/privacy';
  static const String terms = '/terms';
  static const String allowedApps = '/allowed-apps';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );

      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );

      case AppRoutes.servers:
        return MaterialPageRoute(
          builder: (_) => const ServerScreen(),
          settings: settings,
        );

      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );

      case AppRoutes.subscription:
        return MaterialPageRoute(
          builder: (_) => const SubscriptionScreen(),
          settings: settings,
        );

      case AppRoutes.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );

      case AppRoutes.support:
        return MaterialPageRoute(
          builder: (_) => const SupportScreen(),
          settings: settings,
        );

      case AppRoutes.privacy:
        return MaterialPageRoute(
          builder: (_) => const PrivacyPolicyScreen(),
          settings: settings,
        );

      case AppRoutes.terms:
        return MaterialPageRoute(
          builder: (_) => const TermsScreen(),
          settings: settings,
        );

      case AppRoutes.allowedApps:
        return MaterialPageRoute(
          builder: (_) => const AllowedAppsScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
    }
  }
}
