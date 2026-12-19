import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:propertywala_app/core/api/api_client.dart';
import 'package:propertywala_app/core/constants/api_constants.dart';
import 'package:propertywala_app/features/auth/login_screen.dart';
import 'package:propertywala_app/features/home/home_screen.dart';
import 'package:propertywala_app/features/onboarding/onboarding_screen.dart';

class SessionService {
  static bool _isLoggedIn = false;
  static bool _hasCompletedOnboarding = false;
  static String _userPhone = "9876543210";
  static String _userName = "Vijay Sharma";
  static String? _userEmail;
  static String? _authToken;
  static bool _isProMember = false;
  static String _proPlanName = "Free";
  static int _unlockedContactsRemaining = 0;

  static bool get isLoggedIn => _isLoggedIn;
  static bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  static String get userPhone => _userPhone;
  static String get userName => _userName;
  static String? get userEmail => _userEmail;
  static String? get authToken => _authToken;
  static bool get isProMember => _isProMember;
  static String get proPlanName => _proPlanName;
  static int get unlockedContactsRemaining => _unlockedContactsRemaining;

  // Observable notifier for pro state change reactions
  static final ValueNotifier<bool> proStatusNotifier = ValueNotifier<bool>(false);

  static List<File> _getCandidateFiles() {
    final List<File> files = [];
    try {
      // System temp path
      files.add(File('${Directory.systemTemp.path}/propertywala_auth_state.json'));
    } catch (_) {}

    if (!kIsWeb && Platform.isAndroid) {
      try {
        files.add(File('/data/user/0/com.example.propertywala_app/files/auth_state.json'));
      } catch (_) {}
      try {
        files.add(File('/data/data/com.example.propertywala_app/files/auth_state.json'));
      } catch (_) {}
    }

    return files;
  }

  /// Initialize session state from disk
  static Future<void> init() async {
    for (final file in _getCandidateFiles()) {
      try {
        if (await file.exists()) {
          final content = await file.readAsString();
          final data = jsonDecode(content) as Map<String, dynamic>;
          _isLoggedIn = data['isLoggedIn'] as bool? ?? false;
          _hasCompletedOnboarding = data['hasCompletedOnboarding'] as bool? ?? false;
          _userPhone = data['userPhone'] as String? ?? "9876543210";
          _userName = data['userName'] as String? ?? "Vijay Sharma";
          _userEmail = data['userEmail'] as String?;
          _authToken = data['authToken'] as String?;
          _isProMember = data['isProMember'] as bool? ?? false;
          _proPlanName = data['proPlanName'] as String? ?? "Free";
          _unlockedContactsRemaining = data['unlockedContactsRemaining'] as int? ?? 0;
          proStatusNotifier.value = _isProMember;
          debugPrint("SessionService: Loaded session - LoggedIn: $_isLoggedIn, Pro: $_isProMember");
          return;
        }
      } catch (e) {
        debugPrint("SessionService: Error reading candidate file: $e");
      }
    }
  }

  /// Save session state to disk
  static Future<void> _save() async {
    final payload = jsonEncode({
      'isLoggedIn': _isLoggedIn,
      'hasCompletedOnboarding': _hasCompletedOnboarding,
      'userPhone': _userPhone,
      'userName': _userName,
      'userEmail': _userEmail,
      'authToken': _authToken,
      'isProMember': _isProMember,
      'proPlanName': _proPlanName,
      'unlockedContactsRemaining': _unlockedContactsRemaining,
      'updatedAt': DateTime.now().toIso8601String(),
    });

    for (final file in _getCandidateFiles()) {
      try {
        if (!await file.parent.exists()) {
          await file.parent.create(recursive: true);
        }
        await file.writeAsString(payload, flush: true);
        debugPrint("SessionService: Saved session successfully to ${file.path}");
      } catch (e) {
        debugPrint("SessionService: Error saving to ${file.path}: $e");
      }
    }
  }

  /// Activate Pro Membership Plan
  static Future<void> activateProPlan({
    required String planName,
    required int contactLimit,
  }) async {
    _isProMember = true;
    _proPlanName = planName;
    _unlockedContactsRemaining = contactLimit;
    proStatusNotifier.value = true;
    await _save();
  }

  /// Check if user can view contact and optionally decrement
  static bool canViewContact() {
    if (!_isProMember) return false;
    if (_proPlanName.contains("VIP") || _proPlanName.contains("Unlimited")) return true;
    return _unlockedContactsRemaining > 0;
  }

  /// Consume one contact unlock
  static Future<void> consumeContactUnlock() async {
    if (_proPlanName.contains("VIP") || _proPlanName.contains("Unlimited")) return;
    if (_unlockedContactsRemaining > 0) {
      _unlockedContactsRemaining--;
      await _save();
    }
  }

  /// Mark user as logged in
  static Future<void> setLoggedIn(
    bool loggedIn, {
    String? phone,
    String? name,
    String? email,
    String? token,
  }) async {
    _isLoggedIn = loggedIn;
    _hasCompletedOnboarding = true;
    if (phone != null && phone.isNotEmpty) _userPhone = phone;
    if (name != null && name.isNotEmpty) _userName = name;
    if (email != null) _userEmail = email;
    if (token != null) _authToken = token;
    await _save();
  }

  /// Mark onboarding completed
  static Future<void> setOnboardingCompleted(bool completed) async {
    _hasCompletedOnboarding = completed;
    await _save();
  }

  /// Log out user (Revokes Sanctum Bearer Token on backend & clears local auth state)
  static Future<void> logout() async {
    try {
      if (_authToken != null && _authToken!.isNotEmpty) {
        await ApiClient.instance.post(ApiConstants.logout);
      }
    } catch (_) {}
    _isLoggedIn = false;
    _authToken = null;
    await _save();
  }

  /// Decides which screen to show on app launch
  static Widget getInitialScreen() {
    if (_isLoggedIn) {
      return const HomeScreen();
    } else if (_hasCompletedOnboarding) {
      return const LoginScreen();
    } else {
      return const OnboardingScreen();
    }
  }
}
