import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/adaptive_sheet.dart';
import '../../core/error_log.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/settings.dart';
import '../../core/theme/app_theme.dart';
import '../calendar/calendar_sync.dart';
import '../desktop/desktop_tray.dart';
import '../timetable/presentation/lesson_widgets.dart';

/// Appearance toggles and a colour for the app, each kind of lesson and the holidays.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // What each slot looks like without a choice, so the dot shows the real colour.
    final defaults = {
      Slot.accent: defaultAccent,
      Slot.lessonBackground: scheme.surfaceContainerHigh,
      Slot.exam: examYellow,
      Slot.substitution: scheme.tertiary,
      Slot.roomChange: scheme.secondary,
      Slot.cancelled: cancelledRed,
      Slot.irregular: scheme.tertiary,
      Slot.holiday: scheme.tertiaryContainer,
    };
    final names = {
      Slot.accent: l.colorAccent,
      Slot.lessonBackground: l.colorLessonBackground,
      Slot.exam: l.colorExam,
      Slot.substitution: l.colorSubstitution,
      Slot.roomChange: l.colorRoomChange,
      Slot.cancelled: l.colorCancelled,
      Slot.irregular: l.colorIrregular,
      Slot.holiday: l.colorHoliday,
    };

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
          child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.primary)),
        );

    Widget colorTile(Slot slot) => ValueListenableBuilder(
          valueListenable: colors,
          builder: (context, picked, _) => ListTile(
            leading: CircleAvatar(
              radius: 14,
              backgroundColor: picked[slot] ?? defaults[slot],
              child: picked[slot] == null ? null : Icon(Icons.check, size: 16, color: readableOn(picked[slot]!)),
            ),
            title: Text(names[slot]!),
            subtitle: picked[slot] == null ? Text(l.colorDefault) : null,
            onTap: () => _pickColor(context, slot, names[slot]!, picked[slot] ?? defaults[slot]!),
          ),
        );

    Widget lookSwitches(List<(Look, String)> options) => ValueListenableBuilder(
          valueListenable: look,
          builder: (context, on, _) => Column(children: [
            for (final (option, label) in options)
              SwitchListTile(value: on.contains(option), onChanged: (_) => toggleLook(option), title: Text(label)),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          ListTile(
            leading: Image.asset('assets/icon.png', width: 48, height: 48, excludeFromSemantics: true),
            title: Text(l.appTitle),
          ),
          header(l.settingsLook),
          lookSwitches([
            (Look.glass, l.lookGlass),
            (Look.modernCards, l.lookModern),
            (Look.sameColor, l.lookSameColor),
          ]),
          header(l.settingsColors),
          colorTile(Slot.accent),
          header(l.settingsLessonColors),
          for (final s in [Slot.lessonBackground, Slot.exam, Slot.substitution, Slot.roomChange, Slot.cancelled, Slot.irregular]) colorTile(s),
          header(l.colorHoliday),
          colorTile(Slot.holiday),
          header(l.navTimetable),
          lookSwitches([
            (Look.hideNowNext, l.lookHideNowNext),
            (Look.mergeOverBreaks, l.lookMergeBreaks),
          ]),
          if (calendarSyncSupported)
            ValueListenableBuilder(
              valueListenable: look,
              builder: (context, on, _) => SwitchListTile(
                value: on.contains(Look.deviceCalendar),
                onChanged: (v) async {
                  if (v && !await requestCalendarAccess()) return;
                  if (!v) await removeDeviceCalendar();
                  await toggleLook(Look.deviceCalendar);
                },
                title: Text(l.deviceCalendar),
                subtitle: Text(l.deviceCalendarHint),
              ),
            ),
          if (isDesktop) ...[
            header(l.settingsDesktop),
            ValueListenableBuilder(
              valueListenable: look,
              builder: (context, on, _) => SwitchListTile(
                value: on.contains(Look.desktopTray),
                onChanged: (v) async {
                  await toggleLook(Look.desktopTray);
                  await applyDesktopTray(v);
                },
                title: Text(l.desktopTray),
                subtitle: Text(l.desktopTrayHint),
              ),
            ),
          ],
          header(l.settingsNotifications),
          ValueListenableBuilder(
            valueListenable: look,
            builder: (context, on, _) => SwitchListTile(
              value: on.contains(Look.nextDaySummary),
              onChanged: (_) => toggleLook(Look.nextDaySummary),
              title: Text(l.lookNextDay),
              subtitle: Text(l.lookNextDayHint),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: look,
            builder: (context, on, _) => SwitchListTile(
              value: on.contains(Look.homeworkReminder),
              onChanged: (_) => toggleLook(Look.homeworkReminder),
              title: Text(l.homeworkReminder),
              subtitle: Text(l.homeworkReminderHint),
            ),
          ),
          header(l.settingsAbout),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l.privacyTitle),
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PrivacyScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(l.errorLogShare),
            subtitle: Text(l.errorLogHint),
            onTap: () => _shareErrorLog(context),
          ),
        ],
      ),
    );
  }
}

/// Shares the crash log as a file, or says there is none.
Future<void> _shareErrorLog(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final file = await errorLogFile();
  if (!await file.exists() || await file.length() == 0) {
    messenger.showSnackBar(SnackBar(content: Text(l.errorLogEmpty)));
    return;
  }
  await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'text/plain')], subject: l.errorLog));
}

/// What the app stores and sends where.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.privacyTitle)),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + MediaQuery.paddingOf(context).bottom),
        child: Text(l.privacyText, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}

/// A colour wheel (hue around, saturation outwards), a brightness slider and a live sample.
Future<void> _pickColor(BuildContext context, Slot slot, String title, Color start) {
  final l = AppLocalizations.of(context);
  var hsv = HSVColor.fromColor(start);
  return showAdaptiveSheet<void>(
    context,
    (context) => StatefulBuilder(
      builder: (context, setState) {
        final color = hsv.toColor();
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(mainAxisSize: .min, crossAxisAlignment: .start, children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Container(
                height: 56,
                alignment: .center,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                child: Text(l.colorSample, style: TextStyle(color: readableOn(color), fontWeight: .w600)),
              ),
              const SizedBox(height: 16),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: _ColorWheel(hsv: hsv, onChanged: (v) => setState(() => hsv = v)),
                ),
              ),
              Row(children: [
                SizedBox(width: 96, child: Text(l.colorBrightness)),
                Expanded(
                  child: Slider(
                    value: hsv.value,
                    semanticFormatterCallback: (_) => l.colorBrightness,
                    onChanged: (v) => setState(() => hsv = hsv.withValue(v)),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                TextButton(
                  onPressed: () {
                    setSlotColor(slot, null);
                    Navigator.pop(context);
                  },
                  child: Text(l.colorDefault),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () {
                    setSlotColor(slot, color);
                    Navigator.pop(context);
                  },
                  child: Text(l.colorDone),
                ),
              ]),
            ]),
          ),
        );
      },
    ),
  );
}

class _ColorWheel extends StatelessWidget {
  const _ColorWheel({required this.hsv, required this.onChanged});

  final HSVColor hsv;
  final ValueChanged<HSVColor> onChanged;

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(builder: (context, box) {
          final r = box.maxWidth / 2;
          void pick(Offset p) {
            final d = p - Offset(r, r);
            final hue = (math.atan2(d.dy, d.dx) * 180 / math.pi + 360) % 360;
            onChanged(HSVColor.fromAHSV(1, hue, (d.distance / r).clamp(0.0, 1.0), hsv.value));
          }

          return GestureDetector(
            onTapDown: (e) => pick(e.localPosition),
            onPanUpdate: (e) => pick(e.localPosition),
            child: CustomPaint(painter: _WheelPainter(hsv)),
          );
        }),
      );
}

class _WheelPainter extends CustomPainter {
  _WheelPainter(this.hsv);

  final HSVColor hsv;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = SweepGradient(
          colors: [for (var h = 0; h <= 360; h += 60) HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor()],
        ).createShader(rect),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()..shader = const RadialGradient(colors: [Colors.white, Color(0x00FFFFFF)]).createShader(rect),
    );
    // Brightness darkens the whole wheel.
    canvas.drawCircle(c, r, Paint()..color = Colors.black.withValues(alpha: 1 - hsv.value));
    final angle = hsv.hue * math.pi / 180;
    final thumb = c + Offset(math.cos(angle), math.sin(angle)) * (hsv.saturation * r);
    canvas.drawCircle(thumb, 11, Paint()..color = Colors.black);
    canvas.drawCircle(
      thumb,
      10,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_WheelPainter old) => old.hsv != hsv;
}
