import 'package:flutter_test/flutter_test.dart';
import 'package:untis_plus/features/homework/homework.dart';
import 'package:untis_plus/features/rooms/free_rooms_screen.dart';
import 'package:untis_plus/features/timetable/domain/lesson.dart';

Lesson _at(int id, int h, String room, {LessonStatus status = LessonStatus.regular}) => Lesson(
      id: id,
      start: DateTime(2026, 12, 10, h),
      end: DateTime(2026, 12, 10, h, 50),
      status: status,
      rooms: [Named(id: room.hashCode, name: room)],
    );

void main() {
  test('free rooms: busy rooms are left out, free ones say until when', () {
    final lessons = [_at(1, 8, 'A1'), _at(2, 10, 'B2'), _at(3, 8, 'C3', status: LessonStatus.cancelled)];
    final free = freeRooms(lessons, DateTime(2026, 12, 10, 8, 30))!;
    expect(free.map((f) => f.room.name), ['C3', 'B2']);
    expect(free.last.until, DateTime(2026, 12, 10, 10));
  });

  test('free rooms: null on a day without lessons', () {
    expect(freeRooms([_at(1, 8, 'A1')], DateTime(2026, 12, 12, 9)), isNull);
  });

  test('homework ticked off in the app counts as done', () {
    final h = (id: 7, subject: 'M', teacher: '', text: 'S. 12', due: DateTime(2026, 12, 11), done: false);
    expect(withLocalDone([h], {7}).single.done, isTrue);
    expect(withLocalDone([h], {}).single.done, isFalse);
  });
}
