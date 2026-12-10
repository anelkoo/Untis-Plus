// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Untis+';

  @override
  String get loginSubtitle => 'Melde dich mit deinem WebUntis-Konto an.';

  @override
  String get schoolLabel => 'Schule';

  @override
  String get schoolHint => 'Name oder Ort der Schule';

  @override
  String get schoolChange => 'Ändern';

  @override
  String get schoolTooManyResults =>
      'Zu viele Treffer. Gib mehr vom Namen ein.';

  @override
  String get schoolNoResults => 'Keine Schule gefunden.';

  @override
  String get usernameLabel => 'Benutzername';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get rememberMe => 'Angemeldet bleiben';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signOut => 'Abmelden';

  @override
  String signedInAs(String user) {
    return 'Angemeldet als $user';
  }

  @override
  String lastUpdated(String time) {
    return 'Stand $time';
  }

  @override
  String get noLessons => 'Diese Woche keine Stunden.';

  @override
  String get previousWeek => 'Vorige Woche';

  @override
  String get nextWeek => 'Nächste Woche';

  @override
  String get viewDay => 'Tag';

  @override
  String get viewWeek => 'Woche';

  @override
  String get nowLabel => 'Jetzt';

  @override
  String get nextLabel => 'Danach';

  @override
  String get noLessonsDay => 'Kein Unterricht';

  @override
  String get teachersLabel => 'Lehrer';

  @override
  String get roomsLabel => 'Raum';

  @override
  String get classesLabel => 'Klasse';

  @override
  String get previousDay => 'Voriger Tag';

  @override
  String get nextDay => 'Nächster Tag';

  @override
  String untilTime(String time) {
    return 'bis $time';
  }

  @override
  String insteadOf(String name) {
    return 'statt $name';
  }

  @override
  String get teacherSearch => 'Lehrer suchen';

  @override
  String get teacherSearchHint => 'Name oder Kürzel';

  @override
  String get myTimetable => 'Mein Stundenplan';

  @override
  String get addFavourite => 'Zu Favoriten';

  @override
  String get removeFavourite => 'Aus Favoriten entfernen';

  @override
  String get loadingClasses =>
      'Lade alle Klassen-Stundenpläne. Das dauert pro Woche beim ersten Mal kurz.';

  @override
  String get noTeachersFound => 'Keine Lehrkraft gefunden.';

  @override
  String get favouritesLabel => 'Favoriten';

  @override
  String get allTeachersLabel => 'Alle Lehrkräfte';

  @override
  String get roomSearch => 'Raum suchen';

  @override
  String get roomSearchHint => 'Raumname';

  @override
  String get noRoomsFound => 'Kein Raum gefunden.';

  @override
  String get allRoomsLabel => 'Alle Räume';

  @override
  String get otherTimetables => 'Anderer Stundenplan';

  @override
  String get ownTimetable => 'Dein Stundenplan';

  @override
  String breakLabel(String from, String to) {
    return 'Frei $from bis $to';
  }

  @override
  String timetableOf(String name) {
    return 'Stundenplan $name';
  }

  @override
  String get classSearch => 'Klasse suchen';

  @override
  String get classSearchHint => 'Klassenname';

  @override
  String get noClassesFound => 'Keine Klasse gefunden.';

  @override
  String get allClassesLabel => 'Alle Klassen';

  @override
  String get absencesTitle => 'Fehlstunden';

  @override
  String absencesSummary(int lessons, int unexcused) {
    return '$lessons Fehlstunden, davon $unexcused nicht entschuldigt';
  }

  @override
  String absencesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abwesenheiten',
      one: '1 Abwesenheit',
    );
    return '$_temp0';
  }

  @override
  String absenceLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get absencesNone => 'Keine Fehlstunden in diesem Schuljahr.';

  @override
  String get absenceExcused => 'Entschuldigt';

  @override
  String get absenceNotExcused => 'Nicht entschuldigt';

  @override
  String get changesTitle => 'Stundenplan geändert';

  @override
  String changeCancelled(String lesson) {
    return '$lesson: entfällt';
  }

  @override
  String changeSubstitution(String lesson, String teacher) {
    return '$lesson: Vertretung $teacher';
  }

  @override
  String changeRoom(String lesson, String room) {
    return '$lesson: jetzt in $room';
  }

  @override
  String changeExam(String lesson) {
    return '$lesson: Prüfung';
  }

  @override
  String changeAdded(String lesson) {
    return '$lesson: zusätzlich';
  }

  @override
  String changesMore(int count) {
    return '+$count weitere';
  }

  @override
  String get changesChannel => 'Stundenplan-Änderungen';

  @override
  String get moreOptions => 'Weitere Optionen';

  @override
  String get lookSameColor => 'Einfaches Design (alle Stunden in einer Farbe)';

  @override
  String get lookModern =>
      'Modernes Design für Stunden (Streifen statt Farbfläche)';

  @override
  String get lookMergeBreaks =>
      'Gleiche Stunden mit Pause bis 15 Minuten verbinden';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get lookNextDay => 'Abends Nachricht zum nächsten Tag';

  @override
  String get lookNextDayHint =>
      'Ab 17 Uhr: regulärer Unterricht, Test, Entfall, Supplierung oder Raumänderung';

  @override
  String nextDayTitle(String day) {
    return 'Morgen, $day';
  }

  @override
  String get nextDayChannel => 'Nächster Tag';

  @override
  String get nextDayRegular => 'Regulärer Unterricht, keine Änderungen';

  @override
  String nextDayExam(String subjects) {
    return 'Test: $subjects';
  }

  @override
  String nextDayCancelled(String subjects) {
    return 'Entfall: $subjects';
  }

  @override
  String nextDaySubstitution(String subjects) {
    return 'Supplierung: $subjects';
  }

  @override
  String nextDayRoom(String subjects) {
    return 'Raumänderung: $subjects';
  }

  @override
  String get lookGlass => 'Glas-Design (Schwarz/Weiß, durchsichtige Flächen)';

  @override
  String get lookHideNowNext => '„Jetzt“ und „Danach“ im Tag ausblenden';

  @override
  String get widgetNoLessons => 'Keine Stunden in den nächsten Tagen';

  @override
  String get exportCalendar => 'In Kalender exportieren';

  @override
  String exportSaved(String path) {
    return 'Gespeichert: $path';
  }

  @override
  String exportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get retry => 'Nochmal versuchen';

  @override
  String get statusCancelled => 'Entfällt';

  @override
  String get statusSubstitution => 'Vertretung';

  @override
  String get statusIrregular => 'Geändert';

  @override
  String get statusRoomChange => 'Raumänderung';

  @override
  String get settings => 'Einstellungen';

  @override
  String get settingsLook => 'Darstellung';

  @override
  String get settingsColors => 'Farben';

  @override
  String get settingsLessonColors => 'Stunden';

  @override
  String get colorAccent => 'Akzentfarbe der App';

  @override
  String get colorLessonBackground => 'Stunde ohne Änderung';

  @override
  String get colorExam => 'Prüfung';

  @override
  String get colorSubstitution => 'Vertretung (Lehrer oder Fach)';

  @override
  String get colorRoomChange => 'Raumänderung';

  @override
  String get colorCancelled => 'Entfall';

  @override
  String get colorIrregular => 'Geändert';

  @override
  String get colorHoliday => 'Ferien';

  @override
  String get colorDefault => 'Standard';

  @override
  String get colorSample => 'Beispiel';

  @override
  String get colorBrightness => 'Helligkeit';

  @override
  String get colorDone => 'Fertig';

  @override
  String get statusExam => 'Prüfung';

  @override
  String get navTimetable => 'Stundenplan';

  @override
  String get navHomework => 'Hausübung';

  @override
  String get navTests => 'Tests';

  @override
  String get navMore => 'Mehr';

  @override
  String get homeworkNone => 'Keine Hausübung in Sicht.';

  @override
  String get homeworkOverdue => 'Überfällig';

  @override
  String get homeworkToday => 'Heute';

  @override
  String get homeworkTomorrow => 'Morgen';

  @override
  String get homeworkWeek => 'Diese Woche';

  @override
  String get homeworkLater => 'Später';

  @override
  String get homeworkDone => 'Erledigt';

  @override
  String get testsNone => 'Keine Tests in Sicht.';

  @override
  String get errorNetwork =>
      'Keine Verbindung zu WebUntis. Prüfe deine Internetverbindung.';

  @override
  String get errorWrongCredentials => 'Benutzername oder Passwort ist falsch.';

  @override
  String get errorAuthExpired =>
      'Deine Sitzung ist abgelaufen. Melde dich neu an.';

  @override
  String get errorSchoolNotFound =>
      'WebUntis kennt diese Schule nicht mehr. Such sie neu.';

  @override
  String get errorNoPermission => 'Deine Schule gibt diese Daten nicht frei.';

  @override
  String errorServer(String message) {
    return 'WebUntis meldet einen Fehler: $message';
  }

  @override
  String get localHintTitle => 'Nur auf diesem Gerät';

  @override
  String get localHintText =>
      'Abgehakte Hausübungen und eigene Notizen werden nur auf diesem Gerät gespeichert. WebUntis und deine Lehrer sehen sie nicht. Wenn du die App löschst, sind sie weg.';

  @override
  String get dontShowAgain => 'Nicht erneut anzeigen';

  @override
  String get homeworkMarkDone => 'Als erledigt abhaken';

  @override
  String get homeworkMarkOpen => 'Wieder als offen markieren';

  @override
  String get noteLabel => 'Notiz';

  @override
  String get noteAdd => 'Notiz hinzufügen';

  @override
  String get noteHint => 'z. B. Taschenrechner mitnehmen';

  @override
  String get noteSave => 'Speichern';

  @override
  String get noteDelete => 'Löschen';

  @override
  String get freeRooms => 'Freie Räume';

  @override
  String get freeRoomsHint =>
      'Räume ohne Unterricht laut dem Stundenplan aller Klassen. Räume, die diese Woche nie verwendet werden, fehlen.';

  @override
  String freeRoomsAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String freeRoomsUntil(String time) {
    return 'frei bis $time';
  }

  @override
  String get freeRoomsRestOfDay => 'frei bis Schulschluss';

  @override
  String get freeRoomsNone => 'Um diese Zeit ist kein Raum frei.';

  @override
  String get freeRoomsNoLessons => 'An diesem Tag ist kein Unterricht.';

  @override
  String get freeRoomsPickTime => 'Andere Zeit wählen';

  @override
  String get settingsAbout => 'Über die App';

  @override
  String get privacyTitle => 'Datenschutz';

  @override
  String get privacyText =>
      'Untis+ hat keinen eigenen Server, keine Werbung und kein Tracking.\n\nDeine Anmeldedaten liegen verschlüsselt auf diesem Gerät (Schlüsselbund bzw. Android Keystore) und gehen nur an den WebUntis-Server deiner Schule.\n\nDie Schulsuche fragt mobile.webuntis.com nach dem eingegebenen Namen.\n\nStundenplan, Hausübungen, Tests und Fehlstunden kommen von deiner Schule und werden auf diesem Gerät zwischengespeichert, damit die App offline geht.\n\nAbgehakte Hausübungen, eigene Notizen, Einstellungen und das Fehlerprotokoll bleiben nur auf diesem Gerät. Das Fehlerprotokoll verlässt das Gerät nur, wenn du es selbst teilst.\n\nAbmelden löscht die Anmeldedaten. Die App zu löschen entfernt alles.';

  @override
  String get errorLog => 'Fehlerprotokoll';

  @override
  String get errorLogHint =>
      'Abstürze werden nur auf diesem Gerät aufgezeichnet. Du kannst sie teilen, zum Beispiel in einem GitHub-Issue.';

  @override
  String get errorLogShare => 'Fehlerprotokoll teilen';

  @override
  String get errorLogEmpty => 'Bisher keine Fehler aufgezeichnet.';

  @override
  String get errorLogClear => 'Fehlerprotokoll löschen';

  @override
  String get homeworkReminder => 'Abends Erinnerung an Hausübungen';

  @override
  String get homeworkReminderHint =>
      'Ab 17 Uhr, wenn für morgen etwas offen ist';

  @override
  String homeworkReminderTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hausübungen für morgen',
      one: '1 Hausübung für morgen',
    );
    return '$_temp0';
  }

  @override
  String get homeworkReminderChannel => 'Hausübungen';

  @override
  String get shareImage => 'Als Bild teilen';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get statsLoading =>
      'Lade alle Wochen seit Schulbeginn. Das dauert beim ersten Mal etwas.';

  @override
  String statsSummary(int total, int cancelled, int substituted) {
    return '$total Stunden bisher, $cancelled entfallen, $substituted suppliert';
  }

  @override
  String get statsHint => 'Seit Schulbeginn, aus deinem Stundenplan.';

  @override
  String get statsPerSubject => 'Stunden pro Fach';

  @override
  String statsSubjectChanges(int cancelled, int substituted) {
    return '$cancelled entfallen · $substituted suppliert';
  }

  @override
  String get statsCancelledPerMonth => 'Entfall pro Monat';

  @override
  String get statsSubstitutedPerMonth => 'Supplierungen pro Monat';

  @override
  String get statsAbsencesPerMonth => 'Fehlstunden pro Monat';

  @override
  String get deviceCalendar => 'In den Handy-Kalender eintragen';

  @override
  String get deviceCalendarHint =>
      'Eigener Kalender „Untis+“ mit den nächsten 4 Wochen, wird bei jeder Aktualisierung erneuert. Ausschalten löscht ihn.';

  @override
  String get settingsDesktop => 'Desktop';

  @override
  String get desktopTray =>
      'Im Infobereich weiterlaufen und mit dem System starten';

  @override
  String get desktopTrayHint =>
      'Schließen versteckt das Fenster. Das Symbol zeigt die aktuelle und nächste Stunde.';

  @override
  String get trayOpen => 'Öffnen';

  @override
  String get trayQuit => 'Beenden';
}
