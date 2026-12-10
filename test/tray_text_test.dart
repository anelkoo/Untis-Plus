import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:untis_plus/core/l10n/app_localizations_de.dart';
import 'package:untis_plus/features/desktop/desktop_tray.dart';
import 'package:untis_plus/features/timetable/domain/lesson.dart';

Lesson _l(int h, String subject, String room) => Lesson(
      id: h,
      start: DateTime(2026, 12, 10, h),
      end: DateTime(2026, 12, 10, h, 50),
      subjects: [Named(id: h, name: subject)],
      rooms: [Named(id: h, name: room)],
    );

void main() {
  setUpAll(() => initializeDateFormatting('de'));
  final l = AppLocalizationsDe();
  final lessons = [_l(8, 'M', 'R1'), _l(9, 'D', 'R2')];

  test('tray: the running lesson and the next one', () {
    expect(trayText(l, lessons, DateTime(2026, 12, 10, 8, 30)), 'Jetzt: M · R1 · bis 08:50\nDanach: D · R2 · 09:00');
  });

  test('tray: nothing after the last lesson', () {
    expect(trayText(l, lessons, DateTime(2026, 12, 10, 12)), isNull);
  });
}
