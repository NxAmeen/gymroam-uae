import 'dart:ui' show PlatformDispatcher;

import 'package:auth_feature/auth_feature.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'features/push/push.dart';
import 'router.dart';

class MemberApp extends ConsumerWidget {
  const MemberApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Registers the phone for push once a member signs in. Its result is not shown.
    ref.watch(pushSetupProvider);
    final locale = ref.watch(localeProvider);
    // Arabic gets its own typeface; the rest use the Latin one.
    final language =
        locale?.languageCode ?? PlatformDispatcher.instance.locale.languageCode;
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: AppTheme.light(language: language),
      darkTheme: AppTheme.dark(language: language),
      themeMode: ref.watch(themeModeProvider),
      locale: locale,
      localizationsDelegates: localizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
