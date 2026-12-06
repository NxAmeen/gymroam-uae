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
              icon: LucideIcons.ticket,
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
    final total = plan?.visits;
    final ring = total != null && total > 0
        ? subscription.visitsLeft / total
        : null;
    final soft = Colors.white.withValues(alpha: 0.82);
    // The card is dark in both themes, so its text is always light.
    return Reveal(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.lg),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.navyRaised, Color(0xFF0E2A47)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.lime.withValues(alpha: 0.12),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          spacing: 20,
          children: [
            if (ring != null)
              ProgressRing(
                value: ring,
                size: 104,
                fill: AppColors.lime,
                track: Colors.white.withValues(alpha: 0.16),
                child: Text(
                  '${subscription.visitsLeft}',
                  style: text.headlineSmall?.copyWith(color: Colors.white),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  if (plan != null)
                    Pill(
                      planName(l, plan!),
                      icon: LucideIcons.badgeCheck,
                      onCover: true,
                    ),
                  Text(
                    l.visitsLeft('${subscription.visitsLeft}'),
                    style: text.titleLarge?.copyWith(color: Colors.white),
                  ),
                  Text(
                    renews ? l.renewsOn(end) : l.endsOn(end),
                    style: text.bodyMedium?.copyWith(color: soft),
                  ),
                  if (subscription.status == SubscriptionStatus.frozen &&
                      subscription.frozenTo != null)
                    Pill(
                      l.frozenUntil(dateText(context, subscription.frozenTo!)),
                      icon: LucideIcons.snowflake,
                      onCover: true,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
