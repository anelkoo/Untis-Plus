import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/settings.dart';
import '../../homework/lesson_homework.dart';
import '../domain/day_layout.dart';
import '../domain/lesson.dart';
import 'lesson_widgets.dart';

/// One day as a list with full details; today starts with the Now/Next card.
class DayList extends StatelessWidget {
  const DayList({
    super.key,
    required this.day,
    required this.lessons,
    required this.now,
    this.periods = const [],
    this.showClasses = false,
    this.holidays = const [],
  });

  final DateTime day;

  /// Start times of the school's periods, for the hours on cancelled bars; taken from [lessons] when empty.
  final List<int> periods;

  /// In a teacher's timetable, rows name the class instead of the teacher.
  final bool showClasses;
  final List<Lesson> lessons;
  final DateTime now;
  final List<Holiday> holidays;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final holiday = holidayOn(holidays, day);
    final locale = Localizations.localeOf(context).toString();
    final today =
        lessons.where((x) => DateUtils.isSameDay(x.start, day)).toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    // Overlapping lessons (a substitution next to the lesson it replaces) form one group,
    // shown side by side like in the week view.
    final bars = cancelledBars(today);
    final grid = periods.isEmpty ? periodStarts(lessons) : periods;
    final groups = <List<Lesson>>[];
    var groupEnd = DateTime(0);
    for (final x in today.where((x) => !bars.contains(x))) {
      if (groups.isEmpty || !x.start.isBefore(groupEnd)) {
        groups.add([x]);
        groupEnd = x.end;
      } else {
        groups.last.add(x);
        if (x.end.isAfter(groupEnd)) groupEnd = x.end;
      }
    }
    DateTime endOf(List<Lesson> g) =>
        g.map((x) => x.end).reduce((a, b) => a.isAfter(b) ? a : b);
    final nn = nowNext(today, now);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (!look.value.contains(Look.hideNowNext) &&
            (nn.now != null || nn.next != null))
          Card.filled(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  if (nn.now case final current?)
                    _NowNextRow(
                      showClasses: showClasses,
                      label: l.nowLabel,
                      lesson: current,
                      time: l.untilTime(
                        DateFormat.Hm(locale).format(current.end),
                      ),
                    ),
                  if (nn.next case final next?)
                    _NowNextRow(
                      showClasses: showClasses,
                      label: l.nextLabel,
                      lesson: next,
                      time: DateFormat.Hm(locale).format(next.start),
                    ),
                ],
              ),
            ),
          ),
        if (today.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 48),
            child: holiday == null
                ? Text(
                    l.noLessonsDay,
                    textAlign: .center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  )
                : Builder(
                    builder: (context) {
                      final c = holidayColors(context);
                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: c.background,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.beach_access_outlined,
                              size: 40,
                              color: c.foreground,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              holiday.name,
                              textAlign: .center,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: c.foreground),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        for (final (i, group) in groups.indexed) ...[
          if (i > 0 &&
              group.first.start.difference(endOf(groups[i - 1])) >= _minBreak)
            _BreakRow(
              label: l.breakLabel(
                DateFormat.Hm(locale).format(endOf(groups[i - 1])),
                DateFormat.Hm(locale).format(group.first.start),
              ),
            ),
          if (group.length == 1 && !bars.any((b) => _overlaps(b, group.first)))
            _LessonRow(lesson: group.first, locale: locale, showClasses: showClasses, now: now)
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: .stretch,
                children: [
                  for (final lesson in group)
                    Expanded(
                      child: _LessonRow(
                        lesson: lesson,
                        locale: locale,
                        showClasses: showClasses,
                        now: now,
                        compact: group.length > 1,
                      ),
                    ),
                  // The cancelled hours of the replaced lesson: how many hours are gone.
                  SizedBox(
                    width: 32,
                    child: Column(
                      children: [
                        for (final b in cancelledRuns([for (final b in bars) if (group.any((x) => _overlaps(b, x))) b], grid))
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 4, bottom: 4),
                              child: CancelledBar(lesson: b.first, hours: b.hours),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

bool _overlaps(Lesson a, Lesson b) => a.start.isBefore(b.end) && b.start.isBefore(a.end);

const _minBreak = Duration(minutes: 15);

class _BreakRow extends StatelessWidget {
  const _BreakRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const SizedBox(width: 48),
          Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
        ],
      ),
    );
  }
}

class _NowNextRow extends StatelessWidget {
  const _NowNextRow({
    required this.label,
    required this.lesson,
    required this.time,
    required this.showClasses,
  });

  final bool showClasses;
  final String label;
  final Lesson lesson;
  final String time;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListTile(
      onTap: () => showLessonDetails(context, lesson),
      leading: SizedBox(width: 56, child: Text(label, style: text.labelLarge)),
      title: Text(
        lessonTitle(lesson, long: true),
        maxLines: 1,
        overflow: .ellipsis,
      ),
      subtitle: Text(
        [
          time,
          joinNames(lesson.rooms),
          if (showClasses) joinNames(lesson.classes),
        ].where((s) => s.isNotEmpty).join(' · '),
      ),
    );
  }
}

class _LessonRow extends ConsumerWidget {
  const _LessonRow({
    required this.lesson,
    required this.locale,
    required this.showClasses,
    required this.now,
    this.compact = false,
  });

  /// Side by side with another lesson: the times go under the title instead of a column.
  final bool compact;
  final DateTime now;
  final Lesson lesson;
  final String locale;
  final bool showClasses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final homework = ref.watch(lessonHomeworkProvider(lesson));
    final colors = lessonColors(context, lesson);
    // Exams and colours the user picked fill the row; with the week design every lesson sits on its colour.
    final filled =
        colors.solid ||
        !look.value.contains(Look.modernCards) ||
        look.value.contains(Look.glass) ||
        customLessonBackground;
    var theme = Theme.of(context);
    // On a filled background every text and icon takes the card's text colour.
    if (filled) {
      final fg = colors.foreground;
      theme = theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          onSurface: fg,
          onSurfaceVariant: fg,
        ),
        textTheme: theme.textTheme.apply(bodyColor: fg, displayColor: fg),
      );
    }
    final status = lessonStatus(l, lesson);
    final cancelled = lesson.status == .cancelled;
    final details = [
      lesson.examType,
      joinNames(showClasses ? lesson.classes : lesson.teachers),
      joinNames(lesson.rooms),
      ...{
        lesson.lessonText,
        lesson.substitutionText,
        lesson.info,
      }.where((t) => t != lessonTitle(lesson)),
    ].where((s) => s.isNotEmpty).join(' · ');

    final running = !now.isBefore(lesson.start) && now.isBefore(lesson.end);
    final row = Semantics(
      button: true,
      label: semanticsLabel(l, lesson, locale),
      excludeSemantics: true,
      child: Material(
        color: filled ? colors.background : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: filled && !colors.solid && colors.border != null
              ? BorderSide(color: colors.border!, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => showLessonDetails(context, lesson),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 8,
              horizontal: filled ? 8 : 0,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: .stretch,
                children: [
                  if (!compact)
                    SizedBox(
                      width: 48,
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            DateFormat.Hm(locale).format(lesson.start),
                            style: theme.textTheme.labelLarge,
                          ),
                          Text(
                            DateFormat.Hm(locale).format(lesson.end),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Container(
                    width: 6,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: colors.accent,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          lessonTitle(lesson, long: true),
                          style: theme.textTheme.titleMedium?.copyWith(
                            decoration: cancelled
                                ? TextDecoration.lineThrough
                                : null,
                            color: cancelled
                                ? theme.colorScheme.onSurfaceVariant
                                : null,
                          ),
                        ),
                        if (status != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: FittedBox(
                              fit: .scaleDown,
                              alignment: .centerLeft,
                              child: Row(
                              mainAxisSize: .min,
                              children: [
                                Icon(
                                  status.icon,
                                  size: 16,
                                  color:
                                      colors.border ??
                                      theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  status.label,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color:
                                        colors.border ??
                                        theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            ),
                          ),
                        if (compact)
                          Text(
                            timeRange(lesson, locale),
                            style: theme.textTheme.labelMedium,
                          ),
                        if (details.isNotEmpty)
                          Text(
                            details,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        for (final h in homework)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Row(
                              crossAxisAlignment: .start,
                              children: [
                                const Icon(Icons.menu_book_outlined, size: 16),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    h.text,
                                    maxLines: 2,
                                    overflow: .ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ValueListenableBuilder(
                          valueListenable: lessonNotes,
                          builder: (context, notes, _) => switch (notes[noteKey(lesson)]) {
                            final note? => Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Row(crossAxisAlignment: .start, children: [
                                  const Icon(Icons.sticky_note_2_outlined, size: 16),
                                  const SizedBox(width: 4),
                                  Expanded(child: Text(note, maxLines: 2, overflow: .ellipsis)),
                                ]),
                              ),
                            _ => const SizedBox.shrink(),
                          },
                        ),
                        // The lesson that is running: how far along it is.
                        if (running)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: LinearProgressIndicator(
                              value:
                                  now.difference(lesson.start).inSeconds /
                                  lesson.end.difference(lesson.start).inSeconds,
                              minHeight: 4,
                              borderRadius: BorderRadius.circular(2),
                              color: colors.accent,
                              backgroundColor: colors.accent.withValues(
                                alpha: 0.25,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Lessons that are over fade back. Not in the glass design: on black, faded light cards turn
    // dark grey under their black text.
    return now.isBefore(lesson.end) || look.value.contains(Look.glass) ? row : Opacity(opacity: 0.5, child: row);
  }
}
