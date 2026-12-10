import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/failure_text.dart';
import '../../core/l10n/app_localizations.dart';
import '../absences/absences_screen.dart';
import '../../core/settings.dart';
import '../auth/presentation/auth_providers.dart';
import '../rooms/free_rooms_screen.dart';
import '../settings/settings_screen.dart';
import '../stats/stats_screen.dart';
import '../timetable/presentation/timetable_providers.dart';

/// Burger button for every tab's app bar. The drawer belongs to the shell, the outermost Scaffold.
class MenuButton extends StatelessWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
        icon: const Icon(Icons.menu),
        onPressed: () => context.findRootAncestorStateOfType<ScaffoldState>()?.openDrawer(),
      );
}

/// Absences, calendar export, settings and sign out.
class MoreDrawer extends ConsumerWidget {
  const MoreDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    void open(Widget screen) {
      navigator.pop();
      navigator.push(MaterialPageRoute<void>(builder: (_) => screen));
    }

    // Glass design: the drawer is a frosted pane over the timetable.
    Widget frosted(Widget child) => look.value.contains(Look.glass)
        ? BackdropFilter(filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24), child: child)
        : child;
    return Drawer(
      clipBehavior: .antiAlias,
      child: frosted(SafeArea(
        child: ListView(children: [
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: ListTile(
              leading: Image.asset('assets/icon.png', width: 48, height: 48, excludeFromSemantics: true),
              title: Text(l.appTitle, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          const Divider(height: 16, thickness: 0.5),
          ListTile(
            leading: const Icon(Icons.event_busy_outlined),
            title: Text(l.absencesTitle),
            onTap: () => open(const AbsencesScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: Text(l.statsTitle),
            onTap: () => open(const StatsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.meeting_room_outlined),
            title: Text(l.freeRooms),
            onTap: () => open(const FreeRoomsScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.event_outlined),
            title: Text(l.exportCalendar),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              navigator.pop();
              try {
                final path = await exportMyCalendar(ref);
                if (path != null) messenger.showSnackBar(SnackBar(content: Text(l.exportSaved(path))));
              } on Object catch (e) {
                messenger.showSnackBar(SnackBar(content: Text(l.exportFailed(failureText(l, e)))));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(l.settings),
            onTap: () => open(const SettingsScreen()),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(l.signOut),
            onTap: () => ref.read(authProvider.notifier).logout(),
          ),
        ]),
      )),
    );
  }
}
