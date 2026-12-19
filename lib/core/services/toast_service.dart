import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum ToastType {
  success,
  error,
  warning,
  info,
}

/// Service to show standardized Material Toasts (SnackBars) and monitor network connectivity
class ToastService {
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// Show default Flutter Material Toast (SnackBar)
  static void showToast(
    String message, {
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 3),
    BuildContext? context,
    VoidCallback? onRetry,
  }) {
    Color bgColor;
    IconData icon;

    switch (type) {
      case ToastType.success:
        bgColor = const Color(0xFF10B981); // Emerald Green
        icon = Icons.check_circle_rounded;
        break;
      case ToastType.error:
        bgColor = const Color(0xFFEF4444); // Red
        icon = Icons.error_rounded;
        break;
      case ToastType.warning:
        bgColor = const Color(0xFFF59E0B); // Amber
        icon = Icons.warning_rounded;
        break;
      case ToastType.info:
        bgColor = const Color(0xFF3B1E7B); // Primary Purple
        icon = Icons.info_rounded;
        break;
    }

    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      backgroundColor: bgColor,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      duration: duration,
      action: onRetry != null
          ? SnackBarAction(
              label: 'RETRY',
              textColor: Colors.white,
              onPressed: onRetry,
            )
          : null,
    );

    // If context is given and mounted, show via ScaffoldMessenger.of(context)
    if (context != null) {
      try {
        final sm = ScaffoldMessenger.maybeOf(context);
        if (sm != null) {
          sm.hideCurrentSnackBar();
          sm.showSnackBar(snackBar);
          return;
        }
      } catch (_) {}
    }

    // Fallback to global messengerKey
    final currentMessenger = messengerKey.currentState;
    if (currentMessenger != null) {
      currentMessenger.hideCurrentSnackBar();
      currentMessenger.showSnackBar(snackBar);
    }
  }

  /// Convenience helpers
  static void success(String message, {BuildContext? context}) {
    showToast(message, type: ToastType.success, context: context);
  }

  static void error(String message, {BuildContext? context, VoidCallback? onRetry}) {
    showToast(message, type: ToastType.error, context: context, onRetry: onRetry);
  }

  static void warning(String message, {BuildContext? context}) {
    showToast(message, type: ToastType.warning, context: context);
  }

  static void info(String message, {BuildContext? context}) {
    showToast(message, type: ToastType.info, context: context);
  }

  /// Check internet connectivity with latency detection (slow internet)
  /// Returns a record with (isConnected, isSlow)
  static Future<({bool isConnected, bool isSlow})> checkInternet() async {
    if (kIsWeb) {
      return (isConnected: true, isSlow: false);
    }

    final stopwatch = Stopwatch()..start();
    try {
      final lookupResults = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 2));

      if (lookupResults.isNotEmpty && lookupResults[0].rawAddress.isNotEmpty) {
        stopwatch.stop();
        final elapsed = stopwatch.elapsedMilliseconds;
        // If resolution took more than 1500ms, it's slow
        final isSlow = elapsed > 1500;
        return (isConnected: true, isSlow: isSlow);
      } else {
        return (isConnected: false, isSlow: false);
      }
    } on SocketException catch (_) {
      return (isConnected: false, isSlow: false);
    } on TimeoutException catch (_) {
      // Timeout means either no internet or extremely slow
      return (isConnected: false, isSlow: true);
    } catch (_) {
      return (isConnected: false, isSlow: false);
    }
  }

  /// Check connectivity and automatically toast message if offline or slow
  /// Returns true if connected with acceptable speed, false if offline
  static Future<bool> ensureConnected({BuildContext? context}) async {
    final status = await checkInternet();
    if (!status.isConnected) {
      error(
        "No internet connection! Please check your Wi-Fi or mobile data.",
      );
      return false;
    } else if (status.isSlow) {
      warning(
        "Your internet connection is slow. Loading might take longer than usual.",
      );
    }
    return true;
  }
}
