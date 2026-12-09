import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'data_dir.dart';

/// Look toggles from the settings screen.
/// [nextDaySummary] is not a look but saved with them: an evening notification about tomorrow.
enum Look { sameColor, modernCards, hideNowNext, mergeOverBreaks, glass, nextDaySummary }

/// Things whose colour the user can change. A slot without an entry keeps its default.
enum Slot { accent, lessonBackground, exam, substitution, roomChange, cancelled, irregular, holiday }

/// The toggles that are on, and the colours the user picked. Each is a small JSON file in the
/// app support folder.
final look = ValueNotifier<Set<Look>>({});
final colors = ValueNotifier<Map<Slot, Color>>({});

/// Zoom of the week grid: 1 fits the screen, up to [maxZoom] times taller.
final weekZoom = ValueNotifier<double>(1);
const maxZoom = 3.0;

/// The day/week choice from last time; null until the user has picked one.
bool? savedWeekMode;

bool get customLessonBackground => colors.value.containsKey(Slot.lessonBackground);

Future<File> _file(String name) async => File('${(await dataDir(getApplicationSupportDirectory)).path}/$name.json');

Future<void> _save(String name, Object json) async {
  try {
    await (await _file(name)).writeAsString(jsonEncode(json));
  } on Object {
    // Still applies until the app closes.
  }
}

/// Best effort: a missing or broken file keeps everything at its default.
Future<void> loadSettings() async {
  try {
    final names = jsonDecode(await (await _file('look')).readAsString()) as List;
    look.value = {for (final o in Look.values) if (names.contains(o.name)) o};
  } on Object {
    // See above.
  }
  try {
    savedWeekMode = jsonDecode(await (await _file('view')).readAsString()) as bool;
  } on Object {
    // See above.
  }
  try {
    weekZoom.value = (jsonDecode(await (await _file('zoom')).readAsString()) as num).toDouble().clamp(1.0, maxZoom);
  } on Object {
    // See above.
  }
  try {
    final saved = jsonDecode(await (await _file('colors')).readAsString()) as Map;
    colors.value = {for (final s in Slot.values) if (saved[s.name] case final int argb) s: Color(argb)};
  } on Object {
    // See above.
  }
}

/// The day ("2026-12-10") the last next-day summary was about, so each day is told once.
Future<String?> summarySentFor() async {
  try {
    return jsonDecode(await (await _file('summary')).readAsString()) as String;
  } on Object {
    return null;
  }
}

Future<void> saveSummarySentFor(String day) => _save('summary', day);

Future<void> saveWeekMode(bool week) {
  savedWeekMode = week;
  return _save('view', week);
}

/// Zooms the week grid in 5 % steps; false when that changes nothing.
bool setWeekZoom(double zoom) {
  final z = ((zoom * 20).round() / 20).clamp(1.0, maxZoom);
  if (z == weekZoom.value) return false;
  weekZoom.value = z;
  unawaited(_save('zoom', z));
  return true;
}

Future<void> toggleLook(Look option) async {
  look.value = look.value.contains(option) ? ({...look.value}..remove(option)) : {...look.value, option};
  await _save('look', [for (final o in look.value) o.name]);
}

/// Sets the colour of [slot]; null goes back to the default.
Future<void> setSlotColor(Slot slot, Color? color) async {
  colors.value = {...colors.value}..remove(slot);
  if (color != null) colors.value = {...colors.value, slot: color};
  await _save('colors', {for (final e in colors.value.entries) e.key.name: e.value.toARGB32()});
}
