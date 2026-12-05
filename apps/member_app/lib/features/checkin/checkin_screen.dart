import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import '../billing/providers.dart';
import '../billing/subscription_card.dart';
import 'providers.dart';
import 'qr_pass.dart';

class CheckInScreen extends ConsumerWidget {
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabCheckIn),
        actions: [
          IconButton(
            tooltip: l.visitHistory,
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/visits'),
          ),
        ],
      ),
      body: ResponsiveBody(
        child: PlanGate(
          builder: (subscription, plan) => ListView(
            // Clears the raised check-in button.
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            children: [
              const _ManualRequests(),
              // The code comes first so it is visible without scrolling.
              const QrPassView(),
              const SizedBox(height: 16),
              SubscriptionSummary(subscription, plan),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManualRequests extends ConsumerWidget {
  const _ManualRequests();

  Future<void> _answer(
    BuildContext context,
    WidgetRef ref,
    ManualRequest request,
    bool accept,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    try {
      await ref
          .read(checkinRepositoryProvider)
          .answerManualRequest(request.id, accept: accept);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(checkinError(l, error))));
    }
    if (!context.mounted) return;
    ref.invalidate(manualRequestsProvider);
    ref.invalidate(subscriptionProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final requests = ref.watch(manualRequestsProvider).value ?? const [];
    return Column(
      children: [
        for (final request in requests)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    l.manualRequestAsk(
                      l.localeName == 'ar'
                          ? request.gymNameAr
                          : request.gymNameEn,
                    ),
                  ),
                  OverflowBar(
                    children: [
                      TextButton(
                        onPressed: () => _answer(context, ref, request, false),
                        child: Text(l.noIDidNot),
                      ),
                      FilledButton(
                        onPressed: () => _answer(context, ref, request, true),
                        child: Text(l.yesIVisited),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
