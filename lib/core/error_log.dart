import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'data_dir.dart';

/// Crashes, written to a file on this device only. The user can share it from the settings.
Future<File> errorLogFile() async => File('${(await dataDir(getApplicationSupportDirectory)).path}/errors.log');

const _maxBytes = 100 * 1024;

/// Appends [error]; keeps only the newest ~100 KB. Never throws.
Future<void> logError(Object error, StackTrace? stack) async {
  try {
    final file = await errorLogFile();
    final entry = '--- ${DateTime.now().toIso8601String()}\n$error\n${stack ?? ''}\n';
    var text = (await file.exists() ? await file.readAsString() : '') + entry;
    if (text.length > _maxBytes) text = text.substring(text.length - _maxBytes);
    await file.writeAsString(text);
  } on Object {
    // Logging must never crash the app itself.
  }
}
