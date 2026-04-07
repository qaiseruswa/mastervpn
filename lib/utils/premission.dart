import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionUtils {
  // Notification permission (Android 13+ and iOS)
  static Future<bool> requestNotificationPermission() async {
    if (Platform.isIOS) {
      final status = await Permission.notification.request();
      return status.isGranted;
    } else if (Platform.isAndroid) {
      // Android 13+ (API 33+) needs notification permission
      if (await _isAndroid13OrAbove()) {
        final status = await Permission.notification.request();
        return status.isGranted;
      }
      // For older Android versions, notifications are granted by default
      return true;
    }
    return true;
  }

  // VPN permission is handled by flutter_v2ray_plus package
  // We don't need to request it manually here
  static Future<bool> requestVpnPermission() async {
    // VPN permission is automatically requested when starting VPN
    // This function exists for compatibility
    return true;
  }

  static Future<bool> checkVpnPermission() async {
    // VPN permission check is handled by the VPN service
    return true;
  }

  // Ignore battery optimizations (for background VPN connection)
  static Future<bool> requestIgnoreBatteryOptimizations() async {
    if (Platform.isAndroid) {
      final status = await Permission.ignoreBatteryOptimizations.request();
      return status.isGranted;
    }
    return true; // iOS doesn't have this concept
  }

  // Storage permission (if needed for logs/export)
  static Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      if (await _isAndroid13OrAbove()) {
        // Android 13+ uses photos and videos permissions
        final photos = await Permission.photos.request();
        final videos = await Permission.videos.request();
        return photos.isGranted && videos.isGranted;
      } else {
        // For older Android versions
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    }
    return true; // iOS handles storage differently
  }

  // Request all permissions at once
  static Future<Map<String, bool>> requestAllPermissions() async {
    final List<Permission> permissions = [];

    // Add permissions based on platform
    if (Platform.isAndroid) {
      if (await _isAndroid13OrAbove()) {
        permissions.add(Permission.notification);
        permissions.add(Permission.photos);
        permissions.add(Permission.videos);
      } else {
        permissions.add(Permission.storage);
      }
      permissions.add(Permission.ignoreBatteryOptimizations);
    } else if (Platform.isIOS) {
      permissions.add(Permission.notification);
    }

    final results = await permissions.request();

    final Map<String, bool> statusMap = {};

    if (Platform.isAndroid) {
      if (await _isAndroid13OrAbove()) {
        statusMap['notification'] =
            results[Permission.notification]?.isGranted ?? false;
        statusMap['photos'] = results[Permission.photos]?.isGranted ?? false;
        statusMap['videos'] = results[Permission.videos]?.isGranted ?? false;
      } else {
        statusMap['storage'] = results[Permission.storage]?.isGranted ?? false;
      }
      statusMap['battery'] =
          results[Permission.ignoreBatteryOptimizations]?.isGranted ?? false;
    } else if (Platform.isIOS) {
      statusMap['notification'] =
          results[Permission.notification]?.isGranted ?? false;
    }

    return statusMap;
  }

  // Check if app has all required permissions
  static Future<bool> hasRequiredPermissions() async {
    if (Platform.isAndroid) {
      if (await _isAndroid13OrAbove()) {
        final notificationStatus = await Permission.notification.status;
        return notificationStatus.isGranted;
      }
      return true;
    } else if (Platform.isIOS) {
      final notificationStatus = await Permission.notification.status;
      return notificationStatus.isGranted;
    }
    return true;
  }

  // Show permission dialog
  static Future<void> showPermissionDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  // Open app settings
  static Future<bool> openAppSettings() async {
    return await openAppSettings();
  }

  // Helper to check Android version
  static Future<bool> _isAndroid13OrAbove() async {
    if (!Platform.isAndroid) return false;
    return (await _getAndroidVersion()) >= 33;
  }

  static Future<int> _getAndroidVersion() async {
    // This is a simplified version
    // In production, use device_info_plus package
    return 33; // Default to Android 13 for now
  }
}

// Extension for easier permission handling
extension PermissionExtension on Permission {
  Future<bool> isGranted() async {
    final status = await this.status;
    return status.isGranted;
  }

  Future<bool> requestAndCheck() async {
    final status = await this.request();
    return status.isGranted;
  }
}
