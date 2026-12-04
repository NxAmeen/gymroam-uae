import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_client/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import 'providers.dart';

const localizationDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

final themeModeProvider = NotifierProvider<ThemeModeSetting, ThemeMode>(
  ThemeModeSetting.new,
);

class ThemeModeSetting extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.dark;
  void set(ThemeMode mode) => state = mode;
}

/// Null follows the device language.
final localeProvider = NotifierProvider<LocaleSetting, Locale?>(
  LocaleSetting.new,
);

class LocaleSetting extends Notifier<Locale?> {
  @override
  Locale? build() => null;
  void set(Locale locale) => state = locale;
}

/// Starts an app, or shows setup instructions when no backend is configured.
Future<void> runGymRoamApp({
  required Widget app,
  required String redirectUrl,
  AppConfig? config,
  List<Override> Function(SupabaseClient client)? overrides,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  final resolved = config ?? AppConfig.fromEnvironment();
  if (!resolved.isConfigured) {
    runApp(const SetupNeededApp());
    return;
  }
  final client = await initSupabase(resolved);
  runApp(
    ProviderScope(
      // Errors are shown with a retry button instead of retrying silently.
      retry: (_, _) => null,
      overrides: [
        ...?overrides?.call(client),
        authRepositoryProvider.overrideWithValue(
          SupabaseAuthRepository(client, redirectUrl: redirectUrl),
        ),
        profileRepositoryProvider.overrideWithValue(
          SupabaseProfileRepository(client),
        ),
      ],
      child: app,
    ),
  );
}

class SetupNeededApp extends StatelessWidget {
  const SetupNeededApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: localizationDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) {
        final l = AppLocalizations.of(context);
        return Scaffold(
          appBar: AppBar(title: Text(l.setupTitle)),
          body: StateView.empty(
            message: l.setupBody,
            icon: Icons.settings_outlined,
          ),
        );
      },
    ),
  );
}
