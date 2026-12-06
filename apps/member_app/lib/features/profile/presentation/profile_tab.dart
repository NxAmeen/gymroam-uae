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
    final scheme = Theme.of(context).colorScheme;
    final themes = {
      ThemeMode.system: l.themeSystem,
      ThemeMode.light: l.themeLight,
      ThemeMode.dark: l.themeDark,
    };

    Widget row(
      IconData icon,
      String title,
      VoidCallback onTap, {
      Color? colour,
    }) => ListTile(
      minVerticalPadding: 10,
      leading: IconBadge(icon, size: 40, colour: colour),
      title: Text(title),
      trailing: Icon(
        LucideIcons.chevronRight,
        size: 20,
        color: scheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );

    Widget group(int index, List<Widget> rows) => Reveal(
      index: index,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            for (final (i, r) in rows.indexed) ...[
              if (i > 0) const Divider(indent: 72),
              r,
            ],
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.tabProfile)),
      body: ResponsiveBody(
        child: ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 96),
          children: [
            group(0, [
              row(
                LucideIcons.idCard,
                l.profileSetupTitle,
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProfileSetupScreen(),
                  ),
                ),
              ),
              row(
                LucideIcons.ticket,
                l.mySubscription,
                () => context.push('/subscription'),
              ),
              row(
                LucideIcons.receipt,
                l.invoices,
                () => context.push('/invoices'),
              ),
            ]),
            group(1, [
              ListTile(
                leading: const IconBadge(LucideIcons.languages, size: 40),
                title: Text(l.language),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SegmentedButton<String>(
                    // Each language is named in its own script.
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('English')),
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                    ],
                    selected: {Localizations.localeOf(context).languageCode},
                    onSelectionChanged: (set) => ref
                        .read(localeProvider.notifier)
                        .set(Locale(set.first)),
                  ),
                ),
              ),
              ListTile(
                leading: const IconBadge(LucideIcons.sunMoon, size: 40),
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
            ]),
            group(2, [
              row(
                LucideIcons.lifeBuoy,
                l.support,
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SupportScreen(),
                  ),
                ),
              ),
              row(
                LucideIcons.trash2,
                l.deleteAccount,
                () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DeleteAccountScreen(),
                  ),
                ),
                colour: scheme.error,
              ),
              row(
                LucideIcons.logOut,
                l.signOut,
                () => ref.read(authRepositoryProvider).signOut(),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
