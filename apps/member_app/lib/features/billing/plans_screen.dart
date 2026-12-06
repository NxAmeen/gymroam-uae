import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import '../discovery/presentation/providers.dart' show openLinkProvider;
import 'billing_text.dart';
import 'providers.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansState();
}

class _PlansState extends ConsumerState<PlansScreen> {
  bool _busy = false;

  Future<void> _buy(Plan plan, {required bool upgrade}) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(billingRepositoryProvider);
    void say(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));

    final agreed = await _ask(
      title: planName(l, plan),
      body: [
        formatAed(plan.priceFils, l.localeName),
        l.vatIncluded,
        plan.autoRenew ? l.renewsAutomatically : l.noAutoRenew,
        if (upgrade) l.upgradeNote,
      ].join('\n'),
      yes: l.continueToPay,
      no: l.cancel,
    );
    if (agreed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final checkout = await repository.startCheckout(plan.code);
      if (!mounted) return;
      if (checkout.isMock) {
        final success = await _ask(
          title: l.testPayment,
          body:
              '${formatAed(checkout.amountFils, l.localeName)}\n'
              '${l.testPaymentNote}',
          yes: l.payNow,
          no: l.declinePayment,
        );
        if (success != null) {
          await repository.completeMockPayment(
            checkout.paymentId,
            success: success,
          );
          say(success ? l.paymentSuccess : l.paymentFailed);
        }
      } else {
        // Only the gateway's webhook activates the plan.
        await ref.read(openLinkProvider)(checkout.url);
        say(l.paymentPending);
      }
      ref.invalidate(subscriptionProvider);
    } catch (error) {
      say(billingError(l, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _ask({
    required String title,
    required String body,
    required String yes,
    required String no,
  }) => showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(no),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(yes),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(subscriptionProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.plansTitle)),
      body: ResponsiveBody(
        child: ref
            .watch(plansProvider)
            .when(
              loading: () => const StateView.loading(),
              error: (error, _) => StateView.error(
                error,
                onRetry: () => ref.invalidate(plansProvider),
              ),
              data: (plans) => plans.isEmpty
                  ? StateView.empty(message: l.noPlans)
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        for (final (i, plan) in plans.indexed)
                          _card(l, plan, current: current, index: i),
                      ],
                    ),
            ),
      ),
    );
  }

  Widget _card(
    AppLocalizations l,
    Plan plan, {
    Subscription? current,
    int index = 0,
  }) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final held = current?.planId == plan.id;
    Widget line(IconData icon, String label) => Row(
      spacing: 10,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        Expanded(child: Text(label, style: text.bodyLarge)),
      ],
    );
    return Reveal(
      index: index,
      child: Card(
        // The plan the member holds is outlined in the brand colour.
        shape: held
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.md),
                side: BorderSide(color: theme.colorScheme.primary, width: 2),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Row(
                spacing: 12,
                children: [
                  const IconBadge(LucideIcons.ticket),
                  Expanded(child: Text(planName(l, plan), style: text.titleLarge)),
                ],
              ),
              Text(
                formatAed(plan.priceFils, l.localeName),
                style: text.headlineMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Divider(height: 20),
              line(
                LucideIcons.dumbbell,
                l.planSummary('${plan.visits}', '${plan.durationDays}'),
              ),
              line(
                plan.autoRenew ? LucideIcons.refreshCw : LucideIcons.calendar,
                plan.autoRenew ? l.renewsAutomatically : l.noAutoRenew,
              ),
              const SizedBox(height: 4),
              FilledButton(
                key: Key('buy_${plan.code}'),
                onPressed: held || _busy
                    ? null
                    : () => _buy(plan, upgrade: current != null),
                child: Text(held ? l.currentPlan : l.choosePlan),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
