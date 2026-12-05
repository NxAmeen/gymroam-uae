import 'package:design_system/design_system.dart';
import 'package:auth_feature/auth_feature.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/delete_account_screen.dart';
import '../../support/support_screen.dart';
import 'profile_form.dart';

class ProfileTab extends ConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final themes = {
      ThemeMode.system: l.themeSystem,
      ThemeMode.light: l.themeLight,
      ThemeMode.dark: l.themeDark,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l.tabProfile)),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 80),
          children: [
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(l.profileSetupTitle),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProfileSetupScreen(),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.card_membership),
              title: Text(l.mySubscription),
              onTap: () => context.push('/subscription'),
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: Text(l.invoices),
              onTap: () => context.push('/invoices'),
            ),
            ListTile(
              title: Text(l.language),
              subtitle: SegmentedButton<String>(
                // Each language is named in its own script.
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'ar', label: Text('العربية')),
                ],
                selected: {Localizations.localeOf(context).languageCode},
                onSelectionChanged: (set) =>
                    ref.read(localeProvider.notifier).set(Locale(set.first)),
              ),
            ),
            ListTile(
              title: Text(l.theme),
              // Below the label: beside it, large text leaves no room.
              subtitle: DropdownButton<ThemeMode>(
                isExpanded: true,
                value: ref.watch(themeModeProvider),
                items: [
                  for (final entry in themes.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: (mode) =>
                    ref.read(themeModeProvider.notifier).set(mode!),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.support_agent),
              title: Text(l.support),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SupportScreen()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever_outlined),
              title: Text(l.deleteAccount),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DeleteAccountScreen(),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(l.signOut),
              onTap: () => ref.read(authRepositoryProvider).signOut(),
            ),
          ],
        ),
      ),
    );
  }
}
