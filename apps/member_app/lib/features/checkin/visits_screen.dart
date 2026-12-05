import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import '../billing/billing_text.dart';
import 'providers.dart';

class VisitsScreen extends ConsumerWidget {
  const VisitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.visitHistory)),
      body: ResponsiveBody(
        child: ref
            .watch(historyProvider)
            .when(
              loading: () => const StateView.loading(),
              error: (error, _) => StateView.error(
                error,
                onRetry: () => ref.invalidate(historyProvider),
              ),
              data: (visits) => visits.isEmpty
                  ? StateView.empty(message: l.noVisits)
                  : ListView(
                      children: [
                        for (final visit in visits)
                          ListTile(
                            title: Text(
                              l.localeName == 'ar'
                                  ? visit.gymNameAr
                                  : visit.gymNameEn,
                            ),
                            subtitle: Text(
                              visit.status == 'accepted'
                                  ? l.visitAccepted
                                  : reasonText(l, visit.reason ?? '') ??
                                        l.checkinRefused,
                            ),
                            trailing: Text(dateText(context, visit.createdAt)),
                          ),
                      ],
                    ),
            ),
      ),
    );
  }
}
