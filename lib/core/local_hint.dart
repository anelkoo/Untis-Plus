import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'settings.dart';

/// Tells the user that ticks and notes stay on this device, every time until they pick
/// "don't show again".
Future<void> showLocalHint(BuildContext context) async {
  if (localHintOff) return;
  final l = AppLocalizations.of(context);
  var dontShow = false;
  await showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        icon: const Icon(Icons.phone_android),
        title: Text(l.localHintTitle),
        content: Column(mainAxisSize: .min, crossAxisAlignment: .start, children: [
          Text(l.localHintText),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: .leading,
            value: dontShow,
            onChanged: (v) => setState(() => dontShow = v ?? false),
            title: Text(l.dontShowAgain),
          ),
        ]),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    ),
  );
  if (dontShow) await hideLocalHint();
}
