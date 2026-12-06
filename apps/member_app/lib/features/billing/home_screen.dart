import 'package:design_system/design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'subscription_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabHome)),
      body: ResponsiveBody(
        child: PlanGate(
          builder: (subscription, plan) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              SubscriptionSummary(subscription, plan),
              const SizedBox(height: Gap.md),
              Reveal(
                index: 1,
                // Both tiles take the taller one's height, even when a label wraps.
                child: IntrinsicHeight(
                  child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: _Action(
                        icon: LucideIcons.compass,
                        label: l.findGym,
                        onTap: () => context.go('/explore'),
                      ),
                    ),
                    Expanded(
                      child: _Action(
                        icon: LucideIcons.ticket,
                        label: l.mySubscription,
                        onTap: () => context.push('/subscription'),
                      ),
                    ),
                  ],
                ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A large tappable tile with an icon above its label.
class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        child: Column(
          spacing: 12,
          children: [
            IconBadge(icon, size: 48),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
