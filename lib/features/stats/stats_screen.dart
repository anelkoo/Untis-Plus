import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/errors/failure_text.dart';
import '../../core/l10n/app_localizations.dart';
import '../absences/absences.dart';
import '../auth/presentation/auth_providers.dart';
import '../timetable/data/timetable_repository.dart';
import '../timetable/domain/lesson.dart';
import '../timetable/presentation/lesson_widgets.dart';

typedef SubjectStats = ({String subject, int total, int cancelled, int substituted});

/// Per subject, most lessons first: how many there were, how many were cancelled and how many
/// had a substitute. Only lessons that have started by [now] count.
List<SubjectStats> subjectStats(List<Lesson> lessons, DateTime now) {
  final by = <String, List<Lesson>>{};
  for (final x in lessons) {
    if (x.start.isAfter(now) || x.subjects.isEmpty) continue;
    by.putIfAbsent(lessonTitle(x), () => []).add(x);
  }
  return [
    for (final MapEntry(:key, :value) in by.entries)
      (
        subject: key,
        total: value.length,
        cancelled: value.where((x) => x.status == .cancelled).length,
        substituted: value.where((x) => x.status == .substitution).length,
      ),
  ]..sort((a, b) => b.total.compareTo(a.total));
}

/// Count per month (first of the month as the key), oldest first.
Map<DateTime, int> perMonth(Iterable<DateTime> days) {
  final counts = <DateTime, int>{};
  for (final d in days) {
    final m = DateTime(d.year, d.month);
    counts[m] = (counts[m] ?? 0) + 1;
  }
  return Map.fromEntries(counts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)));
}

/// My lessons from the start of the school year until this week. Stored weeks are used as
/// they are; weeks never loaded are fetched once (no change notifications for those).
final yearLessonsProvider = FutureProvider<List<Lesson>>((ref) async {
  final client = await ref.watch(authProvider.future);
  if (client == null) return const [];
  final repo = TimetableRepository(ref.watch(appDatabaseProvider), client);
  final now = DateTime.now();
  var from = DateTime(now.month >= 9 ? now.year : now.year - 1, 9, 1);
  try {
    final year = await client.call('getCurrentSchoolyear') as Map;
    final d = (year['startDate'] as num).toInt();
    from = DateTime(d ~/ 10000, d ~/ 100 % 100, d % 100);
  } on Object {
    // Keeps the 1 September guess.
  }
  final lessons = <Lesson>[];
  for (var m = mondayOf(from); !m.isAfter(now); m = DateTime(m.year, m.month, m.day + 7)) {
    try {
      lessons.addAll((await repo.cached(me, m) ?? await repo.refresh(me, m)).lessons);
    } on Object {
      // A week that fails (holidays, no permission) is left out.
    }
  }
  return lessons;
});

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(text, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
        );

    /// A row with a label, a bar of [value] / [max] and the number.
    Widget bar(String label, int value, int max, {Color? color}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(children: [
            SizedBox(width: 96, child: Text(label, maxLines: 1, overflow: .ellipsis)),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: max == 0 ? 0 : value / max,
                  minHeight: 12,
                  color: color ?? theme.colorScheme.primary,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
            SizedBox(width: 40, child: Text('$value', textAlign: .end)),
          ]),
        );

    Widget months(Map<DateTime, int> counts, Color color) {
      final max = counts.values.fold(0, (a, b) => a > b ? a : b);
      return Column(children: [
        for (final MapEntry(:key, :value) in counts.entries) bar(DateFormat.yMMM(locale).format(key), value, max, color: color),
      ]);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.statsTitle)),
      body: switch (ref.watch(yearLessonsProvider)) {
        AsyncValue(:final List<Lesson> value) => () {
            final now = DateTime.now();
            final subjects = subjectStats(value, now);
            final past = value.where((x) => !x.start.isAfter(now));
            final cancelled = past.where((x) => x.status == .cancelled).toList();
            final substituted = past.where((x) => x.status == .substitution).toList();
            final most = subjects.fold(0, (a, s) => a > s.total ? a : s.total);
            return ListView(padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom), children: [
              ListTile(
                title: Text(l.statsSummary(past.length, cancelled.length, substituted.length)),
                subtitle: Text(l.statsHint),
              ),
              header(l.statsPerSubject),
              for (final s in subjects) ...[
                bar(s.subject, s.total, most),
                if (s.cancelled + s.substituted > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(128, 0, 16, 4),
                    child: Text(
                      l.statsSubjectChanges(s.cancelled, s.substituted),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
              ],
              if (cancelled.isNotEmpty) ...[
                header(l.statsCancelledPerMonth),
                months(perMonth(cancelled.map((x) => x.start)), theme.colorScheme.error),
              ],
              if (substituted.isNotEmpty) ...[
                header(l.statsSubstitutedPerMonth),
                months(perMonth(substituted.map((x) => x.start)), theme.colorScheme.tertiary),
              ],
              header(l.statsAbsencesPerMonth),
              switch (ref.watch(absencesProvider)) {
                AsyncValue(:final List<Absence> value) when value.isEmpty =>
                  ListTile(title: Text(l.absencesNone)),
                AsyncValue(:final List<Absence> value) => () {
                    final counts = <DateTime, int>{};
                    for (final a in value) {
                      final m = DateTime(a.start.year, a.start.month);
                      counts[m] = (counts[m] ?? 0) + (a.lessons ?? 0);
                    }
                    return months(
                      Map.fromEntries(counts.entries.toList()..sort((a, b) => a.key.compareTo(b.key))),
                      theme.colorScheme.secondary,
                    );
                  }(),
                AsyncError(:final error) => ListTile(title: Text(failureText(l, error))),
                _ => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator.adaptive())),
              },
            ]);
          }(),
        AsyncError(:final error) => Center(child: Text(failureText(l, error), textAlign: .center)),
        _ => Center(
            child: Column(mainAxisSize: .min, children: [
              const CircularProgressIndicator.adaptive(),
              const SizedBox(height: 16),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 32), child: Text(l.statsLoading, textAlign: .center)),
            ]),
          ),
      },
    );
  }
}
