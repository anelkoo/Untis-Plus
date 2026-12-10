import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/failure_text.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/striped_row.dart';
import '../timetable/data/timetable_repository.dart';
import '../timetable/domain/lesson.dart';
import '../timetable/presentation/timetable_providers.dart';

typedef FreeRoom = ({Named room, DateTime? until});

/// Rooms with no lesson at [at], from every class's lessons of that week. [until] is when the
/// next lesson in the room starts that day, null if none. Cancelled lessons leave the room free.
/// Null when there are no lessons on [at]'s day at all.
List<FreeRoom>? freeRooms(List<Lesson> lessons, DateTime at) {
  final day = lessons.where((x) => DateUtils.isSameDay(x.start, at) && x.status != .cancelled).toList();
  if (day.isEmpty) return null;
  final rooms = <String, Named>{
    for (final x in lessons)
      for (final r in x.rooms)
        if (r.name.isNotEmpty) r.name: r,
  };
  final busy = {
    for (final x in day)
      if (!x.start.isAfter(at) && x.end.isAfter(at))
        for (final r in x.rooms) r.name,
  };
  DateTime? nextStart(String room) {
    DateTime? next;
    for (final x in day) {
      if (x.start.isAfter(at) && x.rooms.any((r) => r.name == room) && (next == null || x.start.isBefore(next))) {
        next = x.start;
      }
    }
    return next;
  }

  final free = [
    for (final r in rooms.values)
      if (!busy.contains(r.name)) (room: r, until: nextStart(r.name)),
  ];
  // Free the longest first, then by name.
  final never = DateTime(9999);
  return free
    ..sort((a, b) {
      final byTime = (b.until ?? never).compareTo(a.until ?? never);
      return byTime != 0 ? byTime : a.room.name.compareTo(b.room.name);
    });
}

/// Which rooms are free at a time (now unless the user picks another one).
class FreeRoomsScreen extends ConsumerStatefulWidget {
  const FreeRoomsScreen({super.key});

  @override
  ConsumerState<FreeRoomsScreen> createState() => _FreeRoomsScreenState();
}

class _FreeRoomsScreenState extends ConsumerState<FreeRoomsScreen> {
  var _at = DateTime.now();

  Future<void> _pick() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _at,
      firstDate: now.subtract(const Duration(days: 7)),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_at));
    if (time == null) return;
    setState(() => _at = DateTime(day.year, day.month, day.day, time.hour, time.minute));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);
    Widget message(String text) => Padding(
          padding: const EdgeInsets.all(32),
          child: Text(text, textAlign: .center, style: theme.textTheme.bodyLarge),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.freeRooms),
        actions: [IconButton(tooltip: l.freeRoomsPickTime, icon: const Icon(Icons.schedule), onPressed: _pick)],
      ),
      body: ListView(padding: EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom), children: [
        ListTile(
          title: Text(
            l.freeRoomsAt(DateFormat.MMMEd(locale).format(_at), DateFormat.Hm(locale).format(_at)),
            style: theme.textTheme.titleMedium,
          ),
          subtitle: Text(l.freeRoomsHint),
          onTap: _pick,
        ),
        switch (ref.watch(classesWeekProvider(mondayOf(_at)))) {
          AsyncValue(:final Week value) => switch (freeRooms(value.lessons, _at)) {
              null => message(l.freeRoomsNoLessons),
              [] => message(l.freeRoomsNone),
              final rooms => Column(children: [
                  for (final (i, f) in rooms.indexed)
                    stripedRow(
                      context,
                      i,
                      ListTile(
                        leading: const Icon(Icons.meeting_room_outlined),
                        title: Text(f.room.longName.isEmpty || f.room.longName == f.room.name
                            ? f.room.name
                            : '${f.room.name} · ${f.room.longName}'),
                        subtitle: Text(f.until == null
                            ? l.freeRoomsRestOfDay
                            : l.freeRoomsUntil(DateFormat.Hm(locale).format(f.until!))),
                      ),
                    ),
                ]),
            },
          AsyncError(:final error) => message(failureText(l, error)),
          _ => Column(children: [
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator.adaptive()),
              message(l.loadingClasses),
            ]),
        },
      ]),
    );
  }
}
