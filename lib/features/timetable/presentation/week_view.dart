import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/settings.dart';
import '../../homework/lesson_homework.dart';
import '../domain/day_layout.dart';
import '../domain/lesson.dart';
import 'lesson_widgets.dart';

/// Calendar-style week: one column per school day, lessons placed by their real times.
/// Rows come from the lessons themselves, so no separate timegrid call is needed.
class WeekGrid extends StatelessWidget {
  const WeekGrid({
    super.key,
    required this.monday,
    required this.lessons,
    required this.now,
    this.periods = const [],
    this.showClasses = false,
    this.holidays = const [],
  });

  final DateTime monday;

  /// Start times of the school's periods, for the hours on cancelled bars; taken from [lessons] when empty.
  final List<int> periods;

  /// In a teacher's timetable, cards name the class instead of the teacher.
  final bool showClasses;
  final List<Lesson> lessons;
  final DateTime now;
  final List<Holiday> holidays;

  static const _headerHeight =
      44.0; // estimate, only used to fit the grid to the screen

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);
    final weekend = lessons.where((l) => l.start.weekday > 5);
    final dayCount = weekend.isEmpty
        ? 5
        : weekend.map((l) => l.start.weekday).reduce(math.max);
    final days = [
      for (var i = 0; i < dayCount; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];

    int minuteOf(DateTime t) => t.hour * 60 + t.minute;
    final from = lessons.isEmpty
        ? 8 * 60
        : lessons.map((l) => minuteOf(l.start)).reduce(math.min);
    final to = lessons.isEmpty
        ? 16 * 60
        : lessons.map((l) => minuteOf(l.end)).reduce(math.max);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Tall enough that the shortest lesson fits subject, room and teacher at the user's text
        // size; taller when the screen has room. Odd 5-minute slots don't stretch the whole grid.
        final text = Theme.of(context).textTheme;
        final scaler = MediaQuery.textScalerOf(context);
        double line(TextStyle? s) =>
            scaler.scale((s?.fontSize ?? 14) * (s?.height ?? 1.4));
        final axisWidth = scaler.scale(40) + 6;
        final cardHeight =
            line(text.labelLarge) + 2 * line(text.labelSmall) + 8;
        final shortest = lessons.isEmpty
            ? 50
            : math.max(
                lessons
                    .map((l) => l.end.difference(l.start).inMinutes)
                    .reduce(math.min),
                40,
              );
        final scale =
            math.max(
              (constraints.maxHeight - _headerHeight - 8) / (to - from),
              cardHeight / shortest,
            ) *
            weekZoom.value;
        final height = (to - from) * scale;
        double y(DateTime t) => (minuteOf(t) - from) * scale;

        final starts = {for (final l in lessons) minuteOf(l.start)}.toList()
          ..sort();
        final labels = <int>[];
        for (final s in starts) {
          if (labels.isEmpty || (s - labels.last) * scale >= 16) labels.add(s);
        }

        return _PinchZoom(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // Sized by its text, so it grows with larger font settings.
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(width: axisWidth),
                      for (final day in days)
                        Expanded(
                          child: _DayHeader(
                            day: day,
                            locale: locale,
                            today: DateUtils.isSameDay(day, now),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  height: height + 8,
                  child: Row(
                    crossAxisAlignment: .start,
                    children: [
                      SizedBox(
                        width: axisWidth,
                        height: height,
                        child: Stack(
                          children: [
                            for (final m in labels)
                              Positioned(
                                top: (m - from) * scale,
                                right: 6,
                                child: Text(
                                  '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      for (final day in days)
                        Expanded(
                          child: SizedBox(
                            height: height,
                            child: LayoutBuilder(
                              builder: (context, column) {
                                final dayLessons = lessons
                                    .where((l) => DateUtils.isSameDay(l.start, day))
                                    .toList();
                                final bars = cancelledBars(dayLessons);
                                final placed = layoutDay(
                                  dayLessons.where((l) => !bars.contains(l)).toList(),
                                );
                                final grid = periods.isEmpty ? periodStarts(lessons) : periods;
                                // The replacement gets the column; the cancelled hours are a thin bar at its right.
                                const barWidth = 18.0;
                                bool beside(Lesson l) =>
                                    bars.any((b) => b.start.isBefore(l.end) && l.start.isBefore(b.end));
                                final today = DateUtils.isSameDay(day, now);
                                final holiday = holidayOn(holidays, day);
                                final hc = holidayColors(context);
                                return Stack(
                                  children: [
                                    // A thin line at every full hour (8:00, 9:00, ...), behind the lessons.
                                    for (
                                      var m = (from + 59) ~/ 60 * 60;
                                      m <= to;
                                      m += 60
                                    )
                                      Positioned(
                                        top: (m - from) * scale,
                                        left: 0,
                                        right: 0,
                                        child: IgnorePointer(
                                          child: Container(
                                            height: 1,
                                            color: theme
                                                .colorScheme
                                                .outlineVariant,
                                          ),
                                        ),
                                      ),
                                    if (holiday != null)
                                      Positioned.fill(
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 1,
                                          ),
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: hc.background,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          alignment: .topCenter,
                                          child: Text(
                                            holiday.name,
                                            textAlign: .center,
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color: hc.foreground,
                                                ),
                                          ),
                                        ),
                                      ),
                                    for (final b in cancelledRuns(bars, grid))
                                      Positioned(
                                        top: y(b.first.start),
                                        height: math.max(y(b.end) - y(b.first.start) - 2, 18),
                                        right: 1,
                                        width: barWidth - 2,
                                        child: CancelledBar(lesson: b.first, hours: b.hours),
                                      ),
                                    for (final p in placed)
                                      Positioned(
                                        top: y(p.lesson.start),
                                        height: math.max(
                                          y(p.lesson.end) -
                                              y(p.lesson.start) -
                                              2,
                                          18,
                                        ),
                                        left:
                                            (column.maxWidth - (beside(p.lesson) ? barWidth : 0)) /
                                                p.columns *
                                                p.column +
                                            1,
                                        width:
                                            (column.maxWidth - (beside(p.lesson) ? barWidth : 0)) / p.columns - 2,
                                        child: _LessonCard(
                                          lesson: p.lesson,
                                          locale: locale,
                                          showClasses: showClasses,
                                        ),
                                      ),
                                    // Everything before now is shaded: whole earlier days, and today down to the now line.
                                    if (day.isBefore(
                                          DateTime(
                                            now.year,
                                            now.month,
                                            now.day,
                                          ),
                                        ) ||
                                        today)
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        right: 0,
                                        height: today
                                            ? ((minuteOf(now) - from) * scale)
                                                  .clamp(0.0, height)
                                            : height,
                                        child: IgnorePointer(
                                          child: ColoredBox(
                                            color: theme.colorScheme.scrim
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                      ),
                                    // Everything that is over (whole past days, today up to now) is veiled.
                                    if (DateUtils.dateOnly(
                                          day,
                                        ).isBefore(DateUtils.dateOnly(now)) ||
                                        today)
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        right: 0,
                                        height: today
                                            ? y(now).clamp(0.0, height)
                                            : height,
                                        child: IgnorePointer(
                                          child: ColoredBox(
                                            color: theme.colorScheme.surface
                                                .withValues(alpha: 0.55),
                                          ),
                                        ),
                                      ),
                                    if (today &&
                                        minuteOf(now) > from &&
                                        minuteOf(now) < to)
                                      Positioned(
                                        top: y(now) - 1,
                                        left: 0,
                                        right: 0,
                                        child: IgnorePointer(
                                          child: Container(
                                            height: 2,
                                            color: theme.colorScheme.error,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Sets the zoom of the week grid and shows it for a moment, e.g. "110%".
void zoomWeek(BuildContext context, double zoom) {
  if (setWeekZoom(zoom)) showToast(context, '${(weekZoom.value * 100).round()}%');
}

OverlayEntry? _toast;
Timer? _toastTimer;
final _toastText = ValueNotifier('');

/// A small message at the bottom. A new one replaces the one on screen at once, nothing queues up.
void showToast(BuildContext context, String text) {
  _toastText.value = text;
  if (_toast == null) {
    _toast = OverlayEntry(builder: (_) => const _Toast());
    Overlay.of(context).insert(_toast!);
  }
  _toastTimer?.cancel();
  _toastTimer = Timer(const Duration(milliseconds: 900), () {
    _toast?.remove();
    _toast = null;
  });
}

class _Toast extends StatelessWidget {
  const _Toast();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: const Alignment(0, 0.8),
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 150),
          builder: (context, t, child) => Opacity(opacity: t, child: child),
          child: Material(
            color: scheme.inverseSurface,
            elevation: 6,
            shape: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: ValueListenableBuilder(
                valueListenable: _toastText,
                builder: (context, text, _) => Text(
                  text,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scheme.onInverseSurface,
                    fontWeight: .w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two fingers zoom the week grid; a single finger still scrolls and swipes.
class _PinchZoom extends StatefulWidget {
  const _PinchZoom({required this.child});

  final Widget child;

  @override
  State<_PinchZoom> createState() => _PinchZoomState();
}

class _PinchZoomState extends State<_PinchZoom> {
  // Plain pointer events, so a single finger or the mouse still scrolls and swipes as before.
  final _pointers = <int, Offset>{};
  var _startDistance = 0.0;
  var _startZoom = 1.0;

  double get _distance => (_pointers.values.first - _pointers.values.last).distance;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) {
      _pointers[e.pointer] = e.position;
      if (_pointers.length == 2) {
        _startDistance = _distance;
        _startZoom = weekZoom.value;
      }
    },
    onPointerMove: (e) {
      if (!_pointers.containsKey(e.pointer)) return;
      _pointers[e.pointer] = e.position;
      if (_pointers.length == 2 && _startDistance > 0) zoomWeek(context, _startZoom * _distance / _startDistance);
    },
    onPointerUp: (e) => _pointers.remove(e.pointer),
    onPointerCancel: (e) => _pointers.remove(e.pointer),
    child: widget.child,
  );
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.day,
    required this.locale,
    required this.today,
  });

  final DateTime day;
  final String locale;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = today
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    final style = theme.textTheme.labelMedium?.copyWith(
      color: color,
      fontWeight: today ? .bold : null,
    );
    return Column(
      mainAxisAlignment: .center,
      children: [
        Text(DateFormat.E(locale).format(day), style: style),
        Text(DateFormat.Md(locale).format(day), style: style),
      ],
    );
  }
}

class _LessonCard extends ConsumerWidget {
  const _LessonCard({
    required this.lesson,
    required this.locale,
    required this.showClasses,
  });

  final Lesson lesson;
  final String locale;
  final bool showClasses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final homework = ref.watch(lessonHomeworkProvider(lesson)).isNotEmpty;
    final colors = lessonColors(context, lesson);
    final status = lessonStatus(l, lesson);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final cancelled = lesson.status == .cancelled;
    final bar = !colors.solid && (look.value.contains(Look.modernCards) || look.value.contains(Look.glass));
    return Semantics(
      button: true,
      label: semanticsLabel(l, lesson, locale),
      excludeSemantics: true,
      child: Material(
        color: colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: colors.border == null
              ? BorderSide.none
              : BorderSide(color: colors.border!, width: 2),
        ),
        clipBehavior: .antiAlias,
        child: InkWell(
          onTap: () => showLessonDetails(context, lesson),
          // One text block, clipped by the card, so short lessons can't overflow.
          child: Container(
            decoration: bar
                ? BoxDecoration(
                    border: Border(
                      left: BorderSide(color: colors.accent, width: 4),
                    ),
                  )
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: ValueListenableBuilder(
              valueListenable: lessonNotes,
              builder: (context, notes, _) => Text.rich(
                TextSpan(
                  children: [
                    // Icons and title on one line, shrunk to fit instead of wrapping.
                    WidgetSpan(
                      child: FittedBox(
                        fit: .scaleDown,
                        alignment: .centerLeft,
                        child: Text.rich(
                          TextSpan(children: [
                            for (final (show, icon, color) in [
                              (status != null, status?.icon, colors.border ?? colors.foreground),
                              (homework, Icons.menu_book_outlined, colors.foreground),
                              (notes.containsKey(noteKey(lesson)), Icons.sticky_note_2_outlined, colors.foreground),
                            ])
                              if (show)
                                WidgetSpan(
                                  alignment: .middle,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 2),
                                    child: Icon(icon, size: 13, color: color),
                                  ),
                                ),
                            TextSpan(
                              text: lessonTitle(lesson),
                              style: text.labelLarge?.copyWith(
                                color: colors.foreground,
                                fontWeight: .w600,
                                decoration: cancelled ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ]),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                    for (final line in [
                      joinNames(lesson.rooms),
                      joinNames(showClasses ? lesson.classes : lesson.teachers),
                    ])
                      if (line.isNotEmpty)
                        TextSpan(
                          text: '\n$line',
                          style: text.labelSmall?.copyWith(
                            color: colors.foreground,
                          ),
                        ),
                  ],
                ),
                overflow: .clip,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
