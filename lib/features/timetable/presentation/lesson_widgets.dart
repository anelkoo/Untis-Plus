import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/adaptive_sheet.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/local_hint.dart';
import '../../../core/settings.dart';
import '../../homework/lesson_homework.dart';
import '../domain/lesson.dart';

/// Colours for a lesson card. Each subject gets its own stable hue; the container/on-container
/// pair from Material's tonal palette keeps the text readable in light and dark mode.
/// [solid] is set when the whole card is one flat colour (exams, or a colour the user picked).
({Color background, Color foreground, Color accent, Color? border, bool solid})
lessonColors(BuildContext context, Lesson lesson) {
  final scheme = Theme.of(context).colorScheme;
  final slot = switch (lesson.status) {
    .regular => null,
    .exam => Slot.exam,
    .substitution => Slot.substitution,
    .roomChange => Slot.roomChange,
    .cancelled => Slot.cancelled,
    .irregular => Slot.irregular,
  };
  // Exams and changes must be impossible to miss: a flat fill with readable text, unless the user chose another colour.
  // Exams are pure yellow with black text (19.6:1).
  final fill =
      colors.value[slot] ??
      switch (lesson.status) {
        .exam => examYellow,
        .substitution || .irregular => scheme.tertiary,
        .roomChange => scheme.secondary,
        .cancelled => cancelledRed,
        _ => null,
      };
  if (fill != null) {
    final fg = readableOn(fill);
    return (
      background: fill,
      foreground: fg,
      accent: fg,
      border: lesson.status == .cancelled ? null : fg,
      solid: true,
    );
  }
  final subject = look.value.contains(Look.sameColor)
      ? scheme
      : _subjectScheme(_subjectKey(lesson), scheme.brightness);
  final glass = look.value.contains(Look.glass);
  final modern = glass || look.value.contains(Look.modernCards);
  final custom = colors.value[Slot.lessonBackground];
  return (
    // Modern cards sit on a gray a step lighter than the page, so they stand out from it.
    background:
        custom ??
        (modern ? scheme.surfaceContainerHigh : subject.primaryContainer),
    foreground: custom != null
        ? readableOn(custom)
        : modern
        ? scheme.onSurface
        : subject.onPrimaryContainer,
    accent: subject.primary,
    border: switch (lesson.status) {
      .substitution || .irregular => scheme.tertiary,
      .roomChange => scheme.secondary,
      // Glass cards keep a thin light edge, so they read as panes on the black page.
      _ => glass ? scheme.outlineVariant : null,
    },
    solid: false,
  );
}

/// Black or white, whichever reads better on [background].
Color readableOn(Color background) =>
    ThemeData.estimateBrightnessForColor(background) == Brightness.dark
    ? Colors.white
    : Colors.black;

/// School holidays: a solid block, so lesson lines and the grid don't show through.
({Color background, Color foreground}) holidayColors(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  final custom = colors.value[Slot.holiday];
  return custom != null
      ? (background: custom, foreground: readableOn(custom))
      : (
          background: scheme.tertiaryContainer,
          foreground: scheme.onTertiaryContainer,
        );
}

const examYellow = Color(0xFFFFFF00);

/// Muted red, close to how WebUntis shows cancelled lessons.
const cancelledRed = Color(0xFFE49A9A);

String _subjectKey(Lesson l) =>
    l.subjects.isEmpty ? l.lessonText : l.subjects.first.name;

final _schemes = <(String, Brightness), ColorScheme>{};
ColorScheme _subjectScheme(String key, Brightness brightness) =>
    _schemes.putIfAbsent((key, brightness), () {
      // Golden-angle steps, so similar names like "D" and "E" get clearly different hues.
      final hash = key.codeUnits.fold(7, (h, c) => (h * 31 + c) % 1000003);
      final hue = hash * 137.508 % 360;
      return ColorScheme.fromSeed(
        seedColor: HSVColor.fromAHSV(1, hue, 0.55, 0.85).toColor(),
        brightness: brightness,
      );
    });

/// Status as icon plus text, so it never depends on colour alone.
({IconData icon, String label})? lessonStatus(
  AppLocalizations l,
  Lesson lesson,
) => switch (lesson.status) {
  .regular => null,
  .cancelled => (icon: Icons.block, label: l.statusCancelled),
  .substitution => (icon: Icons.swap_horiz, label: l.statusSubstitution),
  .roomChange => (icon: Icons.meeting_room_outlined, label: l.statusRoomChange),
  .irregular => (icon: Icons.info_outline, label: l.statusIrregular),
  .exam => (icon: Icons.assignment_outlined, label: l.statusExam),
};

/// Short title: subject, or the lesson text for events without a subject.
String lessonTitle(Lesson l, {bool long = false}) {
  if (l.subjects.isEmpty) {
    return l.lessonText.isNotEmpty ? l.lessonText : l.substitutionText;
  }
  return l.subjects
      .map((s) => long && s.longName.isNotEmpty ? s.longName : s.name)
      .join(', ');
}

/// Where the user's own note for [lesson] is stored: subject and start, so it survives a refresh.
String noteKey(Lesson lesson) => '${lessonTitle(lesson)}@${lesson.start.toIso8601String()}';

/// Asks for the note text; an empty text removes the note.
Future<void> editLessonNote(BuildContext context, Lesson lesson) async {
  final l = AppLocalizations.of(context);
  final key = noteKey(lesson);
  final controller = TextEditingController(text: lessonNotes.value[key] ?? '');
  final saved = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.noteLabel),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLines: 4,
        minLines: 1,
        textCapitalization: .sentences,
        decoration: InputDecoration(hintText: l.noteHint),
      ),
      actions: [
        if (lessonNotes.value.containsKey(key))
          TextButton(onPressed: () => Navigator.pop(context, ''), child: Text(l.noteDelete)),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l.noteSave)),
      ],
    ),
  );
  controller.dispose();
  if (saved == null) return;
  await setLessonNote(key, saved);
  if (saved.trim().isNotEmpty && context.mounted) await showLocalHint(context);
}

String joinNames(List<Named> names) => names.map((n) => n.name).join(', ');

String timeRange(Lesson l, String locale) =>
    '${DateFormat.Hm(locale).format(l.start)}–${DateFormat.Hm(locale).format(l.end)}';

String semanticsLabel(AppLocalizations l, Lesson lesson, String locale) => [
  lessonTitle(lesson, long: true),
  timeRange(lesson, locale),
  joinNames(lesson.rooms),
  joinNames(lesson.teachers),
  ?lessonStatus(l, lesson)?.label,
].where((s) => s.isNotEmpty).join(', ');

void showLessonDetails(BuildContext context, Lesson lesson) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final status = lessonStatus(l, lesson);
  final scheme = Theme.of(context).colorScheme;

  Widget names(IconData icon, String label, List<Named> list) => ListTile(
    leading: Icon(icon),
    title: Text(
      list
          .map(
            (n) => [
              if (n.longName.isNotEmpty && n.longName != n.name)
                '${n.name} (${n.longName})'
              else
                n.name,
              if (n.original != null && n.original!.isNotEmpty)
                l.insteadOf(n.original!),
            ].join(' · '),
          )
          .join('\n'),
    ),
    subtitle: Text(label),
  );
  Widget text(IconData icon, String value) =>
      ListTile(leading: Icon(icon), title: Text(value));

  showAdaptiveSheet<void>(
    context,
    (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          ListTile(
            title: Text(
              lessonTitle(lesson, long: true),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            subtitle: Text(
              '${DateFormat.MMMMEEEEd(locale).format(lesson.start)} · ${timeRange(lesson, locale)}',
            ),
          ),
          if (status != null)
            ListTile(
              leading: Icon(
                status.icon,
                color: lesson.status == .exam ? scheme.error : scheme.tertiary,
              ),
              title: Text(
                [
                  status.label,
                  lesson.examType,
                ].where((s) => s.isNotEmpty).join(' · '),
              ),
            ),
          if (lesson.teachers.isNotEmpty)
            names(Icons.person_outline, l.teachersLabel, lesson.teachers),
          if (lesson.rooms.isNotEmpty)
            names(Icons.meeting_room_outlined, l.roomsLabel, lesson.rooms),
          if (lesson.classes.isNotEmpty)
            names(Icons.groups_outlined, l.classesLabel, lesson.classes),
          for (final t in {
            lesson.lessonText,
            lesson.substitutionText,
            lesson.info,
          })
            if (t.isNotEmpty) text(Icons.notes, t),
          Consumer(
            builder: (context, ref, _) => Column(
              children: [
                for (final h in ref.watch(lessonHomeworkProvider(lesson)))
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text(h.text),
                    subtitle: Text(l.navHomework),
                  ),
              ],
            ),
          ),
          ValueListenableBuilder(
            valueListenable: lessonNotes,
            builder: (context, notes, _) => ListTile(
              leading: const Icon(Icons.sticky_note_2_outlined),
              title: Text(notes[noteKey(lesson)] ?? l.noteAdd),
              subtitle: notes.containsKey(noteKey(lesson)) ? Text(l.noteLabel) : null,
              onTap: () => editLessonNote(context, lesson),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Cancelled hours next to their replacement: a thin bar in the cancelled colour with how many hours are gone.
class CancelledBar extends StatelessWidget {
  const CancelledBar({super.key, required this.lesson, required this.hours});

  /// The first cancelled lesson, shown when the bar is tapped.
  final Lesson lesson;
  final int hours;

  @override
  Widget build(BuildContext context) {
    final fill = colors.value[Slot.cancelled] ?? cancelledRed;
    final locale = Localizations.localeOf(context).toString();
    return Semantics(
      button: true,
      label: semanticsLabel(AppLocalizations.of(context), lesson, locale),
      excludeSemantics: true,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(4),
        clipBehavior: .antiAlias,
        child: InkWell(
          onTap: () => showLessonDetails(context, lesson),
          child: Center(
            child: Text(
              '$hours',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: readableOn(fill), fontWeight: .bold),
            ),
          ),
        ),
      ),
    );
  }
}
