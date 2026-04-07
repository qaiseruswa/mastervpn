import 'dart:async';
import 'package:flutter/material.dart';

class NotificationService {
  static final GlobalKey<ScaffoldMessengerState> _scaffoldKey =
      GlobalKey<ScaffoldMessengerState>();
  static OverlayEntry? _overlayEntry;
  static Timer? _overlayTimer;
  static bool _isShowingOverlay = false;

  // Get scaffold messenger key
  static GlobalKey<ScaffoldMessengerState> get scaffoldKey => _scaffoldKey;

  static void init() {
    print('✅ Notification Service initialized (Pure Flutter)');
  }

  static void showConnectingNotification() {
    _showSnackBar(
      title: 'Connecting to VPN',
      message: 'Please wait while we establish secure connection...',
      color: Colors.blue,
      icon: Icons.hourglass_empty,
      duration: const Duration(seconds: 5),
    );
  }

  static void showConnectedNotification(String country) {
    _showSnackBar(
      title: 'VPN Connected ✓',
      message: 'Connected to $country. Your connection is secure.',
      color: Colors.green,
      icon: Icons.security,
      duration: const Duration(seconds: 4),
    );

    // Safe overlay call
    _showOverlayNotificationSafe(
      title: 'VPN Connected',
      message: 'Connected to $country',
      color: Colors.green,
      icon: Icons.check_circle,
    );
  }

  static void showDisconnectedNotification() {
    _showSnackBar(
      title: 'VPN Disconnected',
      message: 'Your VPN connection has been disconnected.',
      color: Colors.orange,
      icon: Icons.link_off,
      duration: const Duration(seconds: 3),
    );
  }

  static void showErrorNotification([String? error]) {
    _showSnackBar(
      title: 'VPN Error',
      message: error ?? 'Failed to connect. Please try again.',
      color: Colors.red,
      icon: Icons.error,
      duration: const Duration(seconds: 5),
    );
  }

  static void showSuccessNotification(String message) {
    _showSnackBar(
      title: 'Success',
      message: message,
      color: Colors.green,
      icon: Icons.check_circle,
      duration: const Duration(seconds: 2),
    );
  }

  static void showInfoNotification(String title, String message) {
    _showSnackBar(
      title: title,
      message: message,
      color: Colors.blue,
      icon: Icons.info,
      duration: const Duration(seconds: 3),
    );
  }

  static void showWarningNotification(String title, String message) {
    _showSnackBar(
      title: title,
      message: message,
      color: Colors.orange,
      icon: Icons.warning,
      duration: const Duration(seconds: 3),
    );
  }

  static void _showSnackBar({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (_scaffoldKey.currentState != null) {
      try {
        _scaffoldKey.currentState!.removeCurrentSnackBar();
        _scaffoldKey.currentState!.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        message,
                        style: const TextStyle(fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: color,
            duration: duration,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
            elevation: 6,
          ),
        );
        return;
      } catch (e) {
        print('Error showing snackbar: $e');
      }
    }
    print('🔔 Notification: $title - $message');
  }

  // ✅ FIXED: Safe overlay method that handles missing overlay gracefully
  static void _showOverlayNotificationSafe({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Don't show if already showing
    if (_isShowingOverlay) return;

    final context = _scaffoldKey.currentContext;
    if (context == null) {
      print('⚠️ No context for overlay notification');
      return;
    }

    // ✅ FIXED: Use maybeOf to safely get overlay without throwing
    final overlayState = Overlay.maybeOf(context);

    // ✅ Check if overlay is available
    if (overlayState == null) {
      print('⚠️ Overlay not available - skipping overlay notification');
      return;
    }

    try {
      _overlayEntry = OverlayEntry(
        builder: (context) => Positioned(
          top: 50,
          left: 16,
          right: 16,
          child: Material(
            color: Colors.transparent,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: -100.0, end: 0.0),
              duration: const Duration(milliseconds: 300),
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, value),
                  child: child,
                );
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(icon, color: Colors.white, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            message,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: cancelOverlayNotification,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      overlayState.insert(_overlayEntry!);
      _isShowingOverlay = true;

      _overlayTimer = Timer(duration, () {
        cancelOverlayNotification();
      });
    } catch (e) {
      print('❌ Failed to show overlay: $e');
    }
  }

  static void cancelOverlayNotification() {
    _overlayTimer?.cancel();
    if (_overlayEntry != null && _isShowingOverlay) {
      try {
        _overlayEntry!.remove();
      } catch (e) {
        print('Error removing overlay: $e');
      }
      _overlayEntry = null;
      _isShowingOverlay = false;
    }
  }

  static void showPersistentNotification({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
  }) {
    if (_scaffoldKey.currentState != null) {
      try {
        _scaffoldKey.currentState!.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(message, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: color,
            duration: const Duration(days: 1),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      } catch (e) {
        print('Error showing persistent notification: $e');
      }
    }
  }

  static void showNotificationWithAction({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
    required String actionText,
    required VoidCallback onAction,
    Duration duration = const Duration(seconds: 5),
  }) {
    if (_scaffoldKey.currentState != null) {
      try {
        _scaffoldKey.currentState!.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(message, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            action: SnackBarAction(
              label: actionText,
              textColor: Colors.white,
              onPressed: () {
                onAction();
                cancelNotifications();
              },
            ),
            backgroundColor: color,
            duration: duration,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      } catch (e) {
        print('Error showing notification with action: $e');
      }
    }
  }

  static void cancelNotifications() {
    if (_scaffoldKey.currentState != null) {
      try {
        _scaffoldKey.currentState!.removeCurrentSnackBar();
      } catch (e) {
        print('Error canceling notifications: $e');
      }
    }
    cancelOverlayNotification();
  }

  static void dispose() {
    cancelOverlayNotification();
    _overlayTimer?.cancel();
  }
}
