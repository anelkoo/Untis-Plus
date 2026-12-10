import 'package:flutter_test/flutter_test.dart';
import 'package:untis_plus/features/stats/stats_screen.dart';
import 'package:untis_plus/features/timetable/domain/lesson.dart';

Lesson _l(int day, String subject, [LessonStatus status = LessonStatus.regular]) => Lesson(
      id: day,
      start: DateTime(2026, 11, day, 8),
      end: DateTime(2026, 11, day, 9),
      status: status,
      subjects: [Named(id: subject.hashCode, name: subject)],
    );

void main() {
  test('stats per subject count past lessons, cancellations and substitutes', () {
    final stats = subjectStats([
      _l(2, 'M'),
      _l(3, 'M', LessonStatus.cancelled),
      _l(4, 'D', LessonStatus.substitution),
      _l(30, 'D'), // after "now"
    ], DateTime(2026, 11, 20));
    expect(stats.first, (subject: 'M', total: 2, cancelled: 1, substituted: 0));
    expect(stats.last, (subject: 'D', total: 1, cancelled: 0, substituted: 1));
  });

  test('per month counts by the first of the month, oldest first', () {
    expect(perMonth([DateTime(2026, 12, 3), DateTime(2026, 11, 2), DateTime(2026, 12, 9)]), {
      DateTime(2026, 11): 1,
      DateTime(2026, 12): 2,
    });
  });
}
