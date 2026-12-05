import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:domain_models/domain_models.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'billing_text.dart';
import 'providers.dart';
import 'subscription_card.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repository = ref.read(billingRepositoryProvider);

    Future<void> run(Future<void> Function() action) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await action();
        ref.invalidate(subscriptionProvider);
      } catch (error) {
        messenger.showSnackBar(SnackBar(content: Text(billingError(l, error))));
      }
    }

    Future<void> cancel() async {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(l.cancelRenewalConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.confirm),
            ),
          ],
        ),
      );
      if (yes == true) await run(repository.cancelRenewal);
    }

    Future<void> freeze() async {
      final days = await showDialog<int>(
        context: context,
        builder: (_) => const _FreezeDialog(),
      );
      if (days != null) await run(() => repository.freeze(days));
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.mySubscription)),
      body: ResponsiveBody(
        child: PlanGate(
          builder: (subscription, plan) {
            final active = subscription.status == SubscriptionStatus.active;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SubscriptionSummary(subscription, plan),
                const SizedBox(height: 16),
                if (active)
                  FilledButton(
                    onPressed: () => context.push('/plans'),
                    child: Text(l.changePlan),
                  ),
                if (active && (plan?.freezeAllowed ?? false))
                  OutlinedButton(onPressed: freeze, child: Text(l.freezePlan)),
                if (plan?.autoRenew ?? false)
                  subscription.cancelAtPeriodEnd
                      ? OutlinedButton(
                          onPressed: () => run(repository.resumeRenewal),
                          child: Text(l.resumeRenewal),
                        )
                      : TextButton(
                          onPressed: cancel,
                          child: Text(l.cancelRenewal),
                        ),
                TextButton(
                  onPressed: () => context.push('/invoices'),
                  child: Text(l.invoices),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FreezeDialog extends StatefulWidget {
  const _FreezeDialog();

  @override
  State<_FreezeDialog> createState() => _FreezeDialogState();
}

class _FreezeDialogState extends State<_FreezeDialog> {
  double _days = 7;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.freezePlan),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.freezeNote),
          Slider(
            value: _days,
            min: 7,
            max: 30,
            divisions: 23,
            label: '${_days.round()}',
            onChanged: (v) => setState(() => _days = v),
          ),
          Text(l.daysCount('${_days.round()}')),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _days.round()),
          child: Text(l.confirm),
        ),
      ],
    );
  }
}
