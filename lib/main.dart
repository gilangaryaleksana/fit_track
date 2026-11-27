import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'db/database_helper.dart';
import 'screens/auth_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'services/notification_service.dart';
import 'services/settings_service.dart';
import 'services/api_client.dart';
import 'services/pull_sync_service.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

/// Light/dark is driven by the phone's ambient light sensor.
final themeController = ThemeController();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterForegroundTask.initCommunicationPort();
  themeController.start();
  runApp(const HealthTrackerApp());
}

class HealthTrackerApp extends StatelessWidget {
  const HealthTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SettingsService.instance,
      builder: (context, _) => ValueListenableBuilder<ThemeMode>(
        valueListenable: themeController.mode,
        builder: (context, mode, _) => MaterialApp(
          title: 'Tracking Kesehatan',
          theme: buildAppTheme(Brightness.light),
          darkTheme: buildAppTheme(Brightness.dark),
          themeMode: mode,
          // Screens without an AppBar (login, live tracking) wouldn't update the
          // status bar icons on their own, so they'd vanish on a dark background.
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: Theme.of(context).brightness == Brightness.dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: child!,
          ),
          home: const StartupScreen(),
        ),
      ),
    );
  }
}

/// Key used to remember which LOCAL sqlite user row (not the server's user
/// id) belongs to the account currently logged in via [ApiClient].
const kLocalUserIdKey = 'local_user_id';
const _sessionLoadTimeout = Duration(seconds: 20);

/// Decides where to land: straight into the app if there's a saved session
/// (API token + matching local row), otherwise the Login/Register screen.
class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  final _db = DatabaseHelper.instance;
  bool _loading = true;
  bool _notificationsStarted = false;
  int? _localUserId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    if (!_loading && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }

    try {
      await SettingsService.instance.initialize().timeout(_sessionLoadTimeout);
      final themePreference = SettingsService.instance.themePreference;
      themeController.setManualMode(switch (themePreference) {
        ThemePreference.automatic => null,
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
      });
      if (!_notificationsStarted) {
        _notificationsStarted = true;
        unawaited(_initializeNotifications());
      }

      final loggedIn =
          await ApiClient.instance.isLoggedIn.timeout(_sessionLoadTimeout);
      if (!loggedIn) {
        if (mounted) setState(() => _loading = false);
        return;
      }

      final prefs =
          await SharedPreferences.getInstance().timeout(_sessionLoadTimeout);
      final localId = prefs.getInt(kLocalUserIdKey);
      final localUser = localId == null
          ? null
          : await _db.getUser(localId).timeout(_sessionLoadTimeout);

      if (!mounted) return;
      setState(() {
        _localUserId = localUser?.id;
        _loading = false;
      });

      // Non-blocking: pick up anything added from another device. The local
      // data we already have is shown immediately either way.
      if (localUser != null) {
        PullSyncService.instance.pullActivities(localUser.id!);
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat sesi: $error';
        _loading = false;
      });
    }
  }

  Future<void> _initializeNotifications() async {
    try {
      await NotificationService.instance.initialize();
    } catch (error, stackTrace) {
      debugPrint('Notification initialization failed: $error\n$stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 40),
                const SizedBox(height: 12),
                Text(
                  'Beranda tidak dapat dimuat',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _checkSession,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_localUserId == null) {
      return const AuthScreen();
    }
    return MainNavigationScreen(userId: _localUserId!);
  }
}
