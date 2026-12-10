import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/error_log.dart';
import 'core/settings.dart';
import 'features/desktop/desktop_tray.dart';
import 'features/background/background_refresh.dart';
import 'features/notifications/change_notifier.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    unawaited(logError(details.exception, details.stack));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(logError(error, stack));
    return false;
  };
  await initNotifications().catchError((Object _) {});
  unawaited(scheduleBackgroundRefresh());
  await loadSettings();
  await initDesktop(args);
  runApp(const ProviderScope(child: UntisPlusApp()));
}
