import 'package:flutter_test/flutter_test.dart';
import 'package:untis_plus/core/settings.dart';
import 'package:untis_plus/features/timetable/domain/day_layout.dart';
import 'package:untis_plus/features/timetable/domain/lesson.dart';

Lesson _l(int id, int from, int to, {LessonStatus status = .regular, String room = 'A1'}) => Lesson(
      id: id,
      start: DateTime(2026, 12, 3, from ~/ 100, from % 100),
      end: DateTime(2026, 12, 3, to ~/ 100, to % 100),
      status: status,
      subjects: [const Named(id: 1, name: 'DBI_1')],
      teachers: [const Named(id: 2, name: 'IGLSK')],
      rooms: [Named(id: 3, name: room)],
    );

void main() {
  test('identical lessons without a break become one long lesson', () {
    final merged = mergeDoubles([_l(1, 800, 850), _l(2, 850, 940), _l(3, 940, 1030)]);
    expect((merged.length, merged.single.end.hour, merged.single.end.minute), (1, 10, 30));
    expect(mergeDoubles([_l(1, 800, 850), _l(2, 855, 945)]).length, 2); // a break keeps them apart by default
  });

  test('with the setting on, a break of up to 15 minutes is bridged', () {
    final merged = mergeDoubles([_l(1, 800, 850), _l(2, 855, 945), _l(3, 950, 1040)], overBreaks: true);
    expect(merged.length, 1);
    expect((merged.single.id, merged.single.start.hour, merged.single.end.hour, merged.single.end.minute), (1, 8, 10, 40));
  });

  test('a test, a room change or a long break keeps lessons apart', () {
    expect(mergeDoubles([_l(1, 800, 850), _l(2, 855, 945, status: .exam)], overBreaks: true).length, 2);
    expect(mergeDoubles([_l(1, 800, 850), _l(2, 855, 945, room: 'B2')], overBreaks: true).length, 2);
    expect(mergeDoubles([_l(1, 800, 850), _l(2, 905, 955)], overBreaks: true).length, 1); // exactly 15 minutes
    expect(mergeDoubles([_l(1, 800, 850), _l(2, 920, 1010)], overBreaks: true).length, 2);
  });

  test('zoom snaps to 5 % steps and stays between 100 % and 300 %', () {
    expect(setWeekZoom(1.12), isTrue);
    expect(weekZoom.value, 1.1);
    expect(setWeekZoom(1.11), isFalse);
    setWeekZoom(9);
    expect(weekZoom.value, 3.0);
    setWeekZoom(0.2);
    expect(weekZoom.value, 1.0);
  });
  test('cancelled hours next to a replacement become numbered bars', () {
    final day = [_l(1, 800, 850, status: .cancelled), _l(2, 850, 940, status: .cancelled), _l(3, 800, 940, status: .substitution)];
    expect(cancelledBars(day).map((l) => l.id), [1, 2]);
    expect(cancelledBars([day.first]), isEmpty); // nothing replaces it: stays a normal card
    final run = cancelledRuns(cancelledBars(day), periodStarts(day)).single;
    expect((run.first.id, run.hours), (1, 2)); // two hours gone, one bar
    expect(mergeDoubles([day[0], day[1]]).length, 2); // cancelled hours are not merged
  });
}
