import 'dart:io';

import 'package:device_calendar_plus/device_calendar_plus.dart';

import '../../core/settings.dart';
import '../timetable/data/timetable_repository.dart';
import '../timetable/domain/lesson.dart';
import '../timetable/presentation/lesson_widgets.dart';

/// Phones only: the device calendar is where calendar apps and watches look.
bool get calendarSyncSupported => Platform.isAndroid || Platform.isIOS;

const _calendarName = 'Untis+';

/// How far ahead the device calendar is filled.
const syncWeeks = 4;

DeviceCalendar get _plugin => DeviceCalendar.instance;

/// What one lesson looks like as a calendar event. Cancelled lessons get a marker in the
/// title instead of disappearing, so the gap in the calendar has a reason.
({String title, String location, String description}) eventText(Lesson x, String cancelledLabel) => (
      title: [if (x.status == .cancelled) cancelledLabel, lessonTitle(x, long: true)].join(': '),
      location: joinNames(x.rooms),
      description: [joinNames(x.teachers), x.lessonText, x.substitutionText, x.info].where((s) => s.isNotEmpty).join('\n'),
    );

/// Asks for calendar access; false when the user says no.
Future<bool> requestCalendarAccess() async {
  try {
    return await _plugin.requestPermissions() == CalendarPermissionStatus.granted;
  } on Object {
    return false;
  }
}

Future<String?> _calendarId({required bool create}) async {
  for (final c in await _plugin.listCalendars()) {
    if (c.name == _calendarName && !c.readOnly) return c.id;
  }
  if (!create) return null;
  return _plugin.createCalendar(name: _calendarName, colorHex: '#2F5D8A');
}

/// Replaces the events of the next [syncWeeks] weeks in the app's own "Untis+" calendar with my
/// stored timetable. Never touches other calendars. Does nothing when the switch is off or
/// access is missing; never throws.
Future<void> syncDeviceCalendar(TimetableRepository repo, String cancelledLabel, {DateTime? now}) async {
  if (!calendarSyncSupported || !look.value.contains(Look.deviceCalendar)) return;
  try {
    if (await _plugin.hasPermissions() != CalendarPermissionStatus.granted) return;
    final id = await _calendarId(create: true);
    if (id == null) return;
    final t = now ?? DateTime.now();
    final from = DateTime(t.year, t.month, t.day);
    final weeks = <Lesson>[];
    var to = from;
    // Up to the first week that can't be loaded: later weeks keep what the calendar has.
    for (var m = mondayOf(from), i = 0; i < syncWeeks; m = DateTime(m.year, m.month, m.day + 7), i++) {
      Week? week;
      try {
        week = await repo.refresh(me, m, minAge: const Duration(hours: 6));
      } on Object {
        week = await repo.cached(me, m);
      }
      if (week == null) break;
      weeks.addAll(week.lessons);
      to = DateTime(m.year, m.month, m.day + 7);
    }
    if (!to.isAfter(from)) return;
    final lessons = [for (final x in weeks) if (!x.start.isBefore(from) && x.start.isBefore(to)) x];
    for (final e in await _plugin.listEvents(from, to, calendarIds: [id])) {
      await _plugin.deleteEvent(instanceId: e.instanceId);
    }
    for (final x in lessons) {
      final text = eventText(x, cancelledLabel);
      await _plugin.createEvent(
        calendarId: id,
        title: text.title,
        startDate: x.start,
        endDate: x.end,
        description: text.description,
        location: text.location,
      );
    }
  } on Object {
    // The calendar is a copy; the next refresh tries again.
  }
}

/// Switch off: removes the app's calendar with all its events.
Future<void> removeDeviceCalendar() async {
  if (!calendarSyncSupported) return;
  try {
    if (await _calendarId(create: false) case final id?) await _plugin.deleteCalendar(id);
  } on Object {
    // Nothing to clean up.
  }
}
