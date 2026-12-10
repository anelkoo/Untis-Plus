// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Untis+';

  @override
  String get loginSubtitle => 'Sign in with your WebUntis account.';

  @override
  String get schoolLabel => 'School';

  @override
  String get schoolHint => 'School name or city';

  @override
  String get schoolChange => 'Change';

  @override
  String get schoolTooManyResults => 'Too many results. Type more of the name.';

  @override
  String get schoolNoResults => 'No school found.';

  @override
  String get usernameLabel => 'Username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get rememberMe => 'Stay signed in';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(String user) {
    return 'Signed in as $user';
  }

  @override
  String lastUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get noLessons => 'No lessons this week.';

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

  @override
  String get viewDay => 'Day';

  @override
  String get viewWeek => 'Week';

  @override
  String get nowLabel => 'Now';

  @override
  String get nextLabel => 'Next';

  @override
  String get noLessonsDay => 'No lessons';

  @override
  String get teachersLabel => 'Teacher';

  @override
  String get roomsLabel => 'Room';

  @override
  String get classesLabel => 'Class';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String untilTime(String time) {
    return 'until $time';
  }

  @override
  String insteadOf(String name) {
    return 'instead of $name';
  }

  @override
  String get teacherSearch => 'Find a teacher';

  @override
  String get teacherSearchHint => 'Name or short name';

  @override
  String get myTimetable => 'My timetable';

  @override
  String get addFavourite => 'Add to favourites';

  @override
  String get removeFavourite => 'Remove from favourites';

  @override
  String get loadingClasses =>
      'Loading every class timetable. This takes a moment the first time each week.';

  @override
  String get noTeachersFound => 'No teacher found.';

  @override
  String get favouritesLabel => 'Favourites';

  @override
  String get allTeachersLabel => 'All teachers';

  @override
  String get roomSearch => 'Find a room';

  @override
  String get roomSearchHint => 'Room name';

  @override
  String get noRoomsFound => 'No room found.';

  @override
  String get allRoomsLabel => 'All rooms';

  @override
  String get otherTimetables => 'Other timetables';

  @override
  String get ownTimetable => 'Your timetable';

  @override
  String breakLabel(String from, String to) {
    return 'Free from $from to $to';
  }

  @override
  String timetableOf(String name) {
    return 'Timetable $name';
  }

  @override
  String get classSearch => 'Find a class';

  @override
  String get classSearchHint => 'Class name';

  @override
  String get noClassesFound => 'No class found.';

  @override
  String get allClassesLabel => 'All classes';

  @override
  String get absencesTitle => 'Absences';

  @override
  String absencesSummary(int lessons, int unexcused) {
    return '$lessons missed lessons, $unexcused not excused';
  }

  @override
  String absencesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count absences',
      one: '1 absence',
    );
    return '$_temp0';
  }

  @override
  String absenceLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get absencesNone => 'No absences this school year.';

  @override
  String get absenceExcused => 'Excused';

  @override
  String get absenceNotExcused => 'Not excused';

  @override
  String get changesTitle => 'Timetable changed';

  @override
  String changeCancelled(String lesson) {
    return '$lesson: cancelled';
  }

  @override
  String changeSubstitution(String lesson, String teacher) {
    return '$lesson: substituted by $teacher';
  }

  @override
  String changeRoom(String lesson, String room) {
    return '$lesson: now in $room';
  }

  @override
  String changeExam(String lesson) {
    return '$lesson: exam';
  }

  @override
  String changeAdded(String lesson) {
    return '$lesson: extra lesson';
  }

  @override
  String changesMore(int count) {
    return '+$count more';
  }

  @override
  String get changesChannel => 'Timetable changes';

  @override
  String get moreOptions => 'More options';

  @override
  String get lookSameColor => 'Simple design (one colour for all lessons)';

  @override
  String get lookModern =>
      'Modern lesson design (stripe instead of filled cards)';

  @override
  String get lookMergeBreaks =>
      'Join identical lessons separated by a break of up to 15 minutes';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get lookNextDay => 'Evening message about the next day';

  @override
  String get lookNextDayHint =>
      'From 5 pm: regular lessons, or any tests, cancellations, substitutions and room changes';

  @override
  String nextDayTitle(String day) {
    return 'Tomorrow, $day';
  }

  @override
  String get nextDayChannel => 'Next day';

  @override
  String get nextDayRegular => 'Regular lessons, no changes';

  @override
  String nextDayExam(String subjects) {
    return 'Test: $subjects';
  }

  @override
  String nextDayCancelled(String subjects) {
    return 'Cancelled: $subjects';
  }

  @override
  String nextDaySubstitution(String subjects) {
    return 'Substitution: $subjects';
  }

  @override
  String nextDayRoom(String subjects) {
    return 'Room change: $subjects';
  }

  @override
  String get lookGlass =>
      'Glass design (black and white, see-through surfaces)';

  @override
  String get lookHideNowNext => 'Hide Now and Next in the day view';

  @override
  String get widgetNoLessons => 'No lessons in the next days';

  @override
  String get exportCalendar => 'Export to calendar';

  @override
  String exportSaved(String path) {
    return 'Saved: $path';
  }

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get retry => 'Try again';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusSubstitution => 'Substitution';

  @override
  String get statusIrregular => 'Changed';

  @override
  String get statusRoomChange => 'Room change';

  @override
  String get settings => 'Settings';

  @override
  String get settingsLook => 'Appearance';

  @override
  String get settingsColors => 'Colours';

  @override
  String get settingsLessonColors => 'Lessons';

  @override
  String get colorAccent => 'App accent colour';

  @override
  String get colorLessonBackground => 'Lesson without changes';

  @override
  String get colorExam => 'Exam';

  @override
  String get colorSubstitution => 'Substitution (teacher or subject)';

  @override
  String get colorRoomChange => 'Room change';

  @override
  String get colorCancelled => 'Cancelled';

  @override
  String get colorIrregular => 'Changed';

  @override
  String get colorHoliday => 'Holidays';

  @override
  String get colorDefault => 'Default';

  @override
  String get colorSample => 'Sample';

  @override
  String get colorBrightness => 'Brightness';

  @override
  String get colorDone => 'Done';

  @override
  String get statusExam => 'Exam';

  @override
  String get navTimetable => 'Timetable';

  @override
  String get navHomework => 'Homework';

  @override
  String get navTests => 'Tests';

  @override
  String get navMore => 'More';

  @override
  String get homeworkNone => 'No homework coming up.';

  @override
  String get homeworkOverdue => 'Overdue';

  @override
  String get homeworkToday => 'Today';

  @override
  String get homeworkTomorrow => 'Tomorrow';

  @override
  String get homeworkWeek => 'This week';

  @override
  String get homeworkLater => 'Later';

  @override
  String get homeworkDone => 'Done';

  @override
  String get testsNone => 'No tests coming up.';

  @override
  String get errorNetwork =>
      'Can\'t reach WebUntis. Check your internet connection.';

  @override
  String get errorWrongCredentials => 'Wrong username or password.';

  @override
  String get errorAuthExpired => 'Your session expired. Sign in again.';

  @override
  String get errorSchoolNotFound =>
      'WebUntis no longer knows this school. Search for it again.';

  @override
  String get errorNoPermission => 'Your school doesn\'t share this data.';

  @override
  String errorServer(String message) {
    return 'WebUntis reported an error: $message';
  }

  @override
  String get localHintTitle => 'Saved on this device only';

  @override
  String get localHintText =>
      'Ticked-off homework and your own notes are saved on this device only. WebUntis and your teachers can\'t see them. Deleting the app removes them.';

  @override
  String get dontShowAgain => 'Don\'t show again';

  @override
  String get homeworkMarkDone => 'Tick off as done';

  @override
  String get homeworkMarkOpen => 'Mark as open again';

  @override
  String get noteLabel => 'Note';

  @override
  String get noteAdd => 'Add note';

  @override
  String get noteHint => 'e.g. bring a calculator';

  @override
  String get noteSave => 'Save';

  @override
  String get noteDelete => 'Delete';

  @override
  String get freeRooms => 'Free rooms';

  @override
  String get freeRoomsHint =>
      'Rooms without a lesson according to every class timetable. Rooms not used at all this week are missing.';

  @override
  String freeRoomsAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String freeRoomsUntil(String time) {
    return 'free until $time';
  }

  @override
  String get freeRoomsRestOfDay => 'free for the rest of the school day';

  @override
  String get freeRoomsNone => 'No room is free at this time.';

  @override
  String get freeRoomsNoLessons => 'No lessons on this day.';

  @override
  String get freeRoomsPickTime => 'Pick another time';

  @override
  String get settingsAbout => 'About';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyText =>
      'Untis+ has no server of its own, no ads and no tracking.\n\nYour sign-in details are stored encrypted on this device (Keychain or Android Keystore) and are only sent to your school\'s WebUntis server.\n\nThe school search sends the name you type to mobile.webuntis.com.\n\nTimetable, homework, tests and absences come from your school and are cached on this device so the app works offline.\n\nTicked-off homework, your notes, settings and the error log stay on this device. The error log only leaves it if you share it yourself.\n\nSigning out deletes your sign-in details. Deleting the app removes everything.';

  @override
  String get errorLog => 'Error log';

  @override
  String get errorLogHint =>
      'Crashes are recorded on this device only. You can share them, for example in a GitHub issue.';

  @override
  String get errorLogShare => 'Share error log';

  @override
  String get errorLogEmpty => 'No errors recorded so far.';

  @override
  String get errorLogClear => 'Clear error log';

  @override
  String get homeworkReminder => 'Evening homework reminder';

  @override
  String get homeworkReminderHint =>
      'From 5 pm, when something is due tomorrow';

  @override
  String homeworkReminderTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count homework tasks due tomorrow',
      one: '1 homework due tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get homeworkReminderChannel => 'Homework';

  @override
  String get shareImage => 'Share as image';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsLoading =>
      'Loading every week since the start of the school year. This takes a moment the first time.';

  @override
  String statsSummary(int total, int cancelled, int substituted) {
    return '$total lessons so far, $cancelled cancelled, $substituted with a substitute';
  }

  @override
  String get statsHint =>
      'Since the start of the school year, from your timetable.';

  @override
  String get statsPerSubject => 'Lessons per subject';

  @override
  String statsSubjectChanges(int cancelled, int substituted) {
    return '$cancelled cancelled · $substituted substituted';
  }

  @override
  String get statsCancelledPerMonth => 'Cancellations per month';

  @override
  String get statsSubstitutedPerMonth => 'Substitutions per month';

  @override
  String get statsAbsencesPerMonth => 'Missed lessons per month';

  @override
  String get deviceCalendar => 'Add to the phone\'s calendar';

  @override
  String get deviceCalendarHint =>
      'Its own \"Untis+\" calendar with the next 4 weeks, renewed on every refresh. Turning it off deletes it.';

  @override
  String get settingsDesktop => 'Desktop';

  @override
  String get desktopTray =>
      'Keep running in the tray and start with the system';

  @override
  String get desktopTrayHint =>
      'Closing hides the window. The icon shows the current and next lesson.';

  @override
  String get trayOpen => 'Open';

  @override
  String get trayQuit => 'Quit';
}
