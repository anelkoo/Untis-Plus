import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/device_localizations.dart';
import '../../core/settings.dart';
import '../timetable/domain/lesson.dart';
import '../timetable/presentation/lesson_widgets.dart';

bool get isDesktop => Platform.isWindows || Platform.isLinux || Platform.isMacOS;

/// Started by autostart: open hidden, in the tray only.
const minimizedArg = '--minimized';

/// My lessons of this week; the timetable screen keeps it current, the tray reads it.
final trayLessons = ValueNotifier<List<Lesson>>(const []);

/// "Now: Maths, R 204 until 09:40" and "Next: …" for [now], or null without lessons left today.
@visibleForTesting
String? trayText(AppLocalizations l, List<Lesson> lessons, DateTime now) {
  final today = [
    for (final x in lessons)
      if (x.start.year == now.year && x.start.month == now.month && x.start.day == now.day && x.status != .cancelled && x.end.isAfter(now)) x,
  ]..sort((a, b) => a.start.compareTo(b.start));
  if (today.isEmpty) return null;
  String line(String label, Lesson x) => [
        '$label: ${lessonTitle(x)}',
        joinNames(x.rooms),
        // Running: when it ends. Coming: when it starts.
        if (x.start.isAfter(now)) DateFormat.Hm(l.localeName).format(x.start) else l.untilTime(DateFormat.Hm(l.localeName).format(x.end)),
      ].where((s) => s.isNotEmpty).join(' · ');
  final running = today.first.start.isAfter(now) ? null : today.first;
  final next = today.where((x) => x.start.isAfter(now)).firstOrNull;
  return [
    if (running != null) line(l.nowLabel, running),
    if (next != null) line(l.nextLabel, next),
  ].join('\n');
}

class _Tray with TrayListener, WindowListener {
  Timer? _timer;

  Future<void> start() async {
    final l = deviceLocalizations();
    await trayManager.setIcon(Platform.isWindows ? 'assets/tray.ico' : 'assets/icon.png');
    await trayManager.setContextMenu(Menu(items: [
      MenuItem(key: 'open', label: l.trayOpen),
      MenuItem.separator(),
      MenuItem(key: 'quit', label: l.trayQuit),
    ]));
    trayManager.addListener(this);
    windowManager.addListener(this);
    // Closing the window hides it; "Quit" in the tray ends the app.
    await windowManager.setPreventClose(true);
    trayLessons.addListener(_update);
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _update());
    _update();
  }

  Future<void> stop() async {
    _timer?.cancel();
    trayLessons.removeListener(_update);
    trayManager.removeListener(this);
    windowManager.removeListener(this);
    await windowManager.setPreventClose(false);
    await trayManager.destroy();
  }

  void _update() {
    final l = deviceLocalizations();
    unawaited(trayManager.setToolTip(trayText(l, trayLessons.value, DateTime.now()) ?? l.appTitle));
  }

  Future<void> _show() async {
    await windowManager.show();
    await windowManager.focus();
  }

  @override
  void onTrayIconMouseDown() => unawaited(_show());

  @override
  void onTrayIconRightMouseDown() => unawaited(trayManager.popUpContextMenu());

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'open':
        unawaited(_show());
      case 'quit':
        unawaited(windowManager.setPreventClose(false).then((_) => windowManager.destroy()));
    }
  }

  @override
  void onWindowClose() => unawaited(windowManager.hide());
}

_Tray? _tray;

/// Start with the login, hidden in the tray: a Run entry in the Windows registry, an
/// autostart .desktop file on Linux. macOS is left out (it needs a signed login item).
Future<void> _setAutostart(bool on) async {
  final exe = Platform.resolvedExecutable;
  if (Platform.isWindows) {
    const key = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
    await Process.run('reg', on
        ? ['add', key, '/v', 'Untis+', '/t', 'REG_SZ', '/d', '"$exe" $minimizedArg', '/f']
        : ['delete', key, '/v', 'Untis+', '/f']);
  } else if (Platform.isLinux) {
    final home = Platform.environment['XDG_CONFIG_HOME'] ?? '${Platform.environment['HOME']}/.config';
    final file = File('$home/autostart/untis-plus.desktop');
    if (on) {
      await file.parent.create(recursive: true);
      await file.writeAsString('[Desktop Entry]\nType=Application\nName=Untis+\nExec="$exe" $minimizedArg\nX-GNOME-Autostart-enabled=true\n');
    } else if (await file.exists()) {
      await file.delete();
    }
  }
}

/// Before runApp on desktop: the window, and the tray when the setting is on.
Future<void> initDesktop(List<String> args) async {
  if (!isDesktop) return;
  try {
    await windowManager.ensureInitialized();
    if (look.value.contains(Look.desktopTray)) {
      await applyDesktopTray(true);
      if (args.contains(minimizedArg)) {
        await windowManager.waitUntilReadyToShow(null, () => windowManager.hide());
      }
    }
  } on Object {
    // Without tray and autostart the app works as a plain window.
  }
}

/// Turns the tray icon, hide-on-close and start-with-the-system on or off together.
Future<void> applyDesktopTray(bool on) async {
  if (!isDesktop) return;
  try {
    if (on) {
      _tray ??= _Tray();
      await _tray!.start();
      await _setAutostart(true);
    } else {
      await _tray?.stop();
      _tray = null;
      await _setAutostart(false);
    }
  } on Object {
    // Best effort, see initDesktop.
  }
}
