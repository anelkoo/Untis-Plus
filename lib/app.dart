import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/app_localizations.dart';
import 'core/settings.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/auth_providers.dart';
import 'features/auth/presentation/login_screen.dart';
import 'home_shell.dart';

class UntisPlusApp extends ConsumerWidget {
  const UntisPlusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    return ListenableBuilder(listenable: Listenable.merge([colors, look]), builder: (context, _) {
      final glass = look.value.contains(Look.glass);
      return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: glass ? glassTheme(.light) : appTheme(.light, colors.value[Slot.accent] ?? defaultAccent),
      darkTheme: glass ? glassTheme(.dark) : appTheme(.dark, colors.value[Slot.accent] ?? defaultAccent),
      // The glass design is always dark; the system setting only counts for the normal design.
      builder: glass ? (context, child) => Stack(children: [const GlassBackground(), ?child]) : null,
      themeMode: glass ? .dark : .system,
      // Flutter's generated list still points at the old flutter_localizations delegates, which
      // material_ui widgets don't read, so Material/Cupertino strings come from material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: switch (auth) {
        AsyncData(value: null) => const LoginScreen(),
        AsyncData() => const HomeShell(),
        _ => const Scaffold(body: Center(child: CircularProgressIndicator.adaptive())),
      },
    );
    });
  }
}
