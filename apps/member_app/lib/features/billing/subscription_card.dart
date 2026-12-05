import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'billing_text.dart';
import 'providers.dart';

/// Loads the member's plan and shows it, or the way to get one.
class PlanGate extends ConsumerWidget {
  const PlanGate({super.key, required this.builder});

  final Widget Function(Subscription subscription, Plan? plan) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final subscription = ref.watch(subscriptionProvider);
    final plans = ref.watch(plansProvider);
    if (subscription.hasError && !subscription.isLoading) {
      return StateView.error(
        subscription.error!,
        onRetry: () {
          ref.invalidate(plansProvider);
          ref.invalidate(subscriptionProvider);
        },
      );
    }
    if (!subscription.hasValue) return const StateView.loading();
    final value = subscription.value;
    if (value == null) {
      return Column(
        children: [
          Expanded(
            child: StateView.empty(
              message: l.noPlan,
              icon: Icons.card_membership,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 64),
            child: FilledButton(
              onPressed: () => context.push('/plans'),
              child: Text(l.viewPlans),
            ),
          ),
        ],
      );
    }
    // A retired plan is not in the list; the member still holds it.
    final plan = plans.value?.where((p) => p.id == value.planId).firstOrNull;
    return builder(value, plan);
  }
}

class SubscriptionSummary extends StatelessWidget {
  const SubscriptionSummary(this.subscription, this.plan, {super.key});

  final Subscription subscription;
  final Plan? plan;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final renews =
        (plan?.autoRenew ?? false) && !subscription.cancelAtPeriodEnd;
    final end = dateText(context, subscription.endsAt);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            if (plan != null) Text(planName(l, plan!)),
            Text(
              l.visitsLeft('${subscription.visitsLeft}'),
              style: text.headlineSmall,
            ),
            Text(renews ? l.renewsOn(end) : l.endsOn(end)),
            if (subscription.status == SubscriptionStatus.frozen &&
                subscription.frozenTo != null)
              Text(l.frozenUntil(dateText(context, subscription.frozenTo!))),
          ],
        ),
      ),
    );
  }
}
