import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:untis_plus/core/l10n/app_localizations.dart';
import 'package:untis_plus/features/notifications/change_notifier.dart';
import 'package:untis_plus/features/timetable/domain/lesson.dart';
import 'package:untis_plus/features/timetable/domain/timetable_diff.dart';

LessonChange _c(ChangeKind kind, {int hour = 8}) => (
      kind: kind,
      lesson: Lesson(
        id: 1,
        start: DateTime(2026, 11, 23, hour, 50),
        end: DateTime(2026, 11, 23, hour + 1, 40),
        subjects: const [Named(id: 1, name: 'AM')],
        teachers: const [Named(id: 2, name: 'MUE')],
        rooms: const [Named(id: 3, name: 'E14')],
      ),
    );

void main() {
  setUpAll(() => initializeDateFormatting());

  test('German lines name day, date, time and subject', () {
    final l = lookupAppLocalizations(const Locale('de'));
    expect(changeText(l, 'de', _c(.cancelled)), 'Mo 23.11. 08:50 AM: entfällt');
    expect(changeText(l, 'de', _c(.substitution)), 'Mo 23.11. 08:50 AM: Vertretung MUE');
    expect(changeText(l, 'de', _c(.roomChanged)), 'Mo 23.11. 08:50 AM: jetzt in E14');
  });

  test('long lists are cut after five lines', () {
    final l = lookupAppLocalizations(const Locale('en'));
    final body = changesBody(l, 'en', [for (var i = 0; i < 7; i++) _c(.exam)]);
    expect(body.split('\n'), hasLength(6));
    expect(body, startsWith('Mon 11/23 08:50 AM: exam'));
    expect(body, endsWith('+2 more'));
  });

  test('next-day summary: regular, or what is special', () {
    final l = lookupAppLocalizations(const Locale('de'));
    Lesson x(LessonStatus status, String subject) => Lesson(
          id: 1,
          start: DateTime(2026, 11, 24, 8),
          end: DateTime(2026, 11, 24, 9),
          subjects: [Named(id: 1, name: subject)],
          status: status,
        );
    expect(nextDayText(l, [x(.regular, 'D')]), 'Regulärer Unterricht, keine Änderungen');
    expect(
      nextDayText(l, [x(.exam, 'AM'), x(.cancelled, 'E'), x(.substitution, 'D'), x(.roomChange, 'BSP')]),
      'Test: AM\nEntfall: E\nSupplierung: D\nRaumänderung: BSP',
    );
  });
}
