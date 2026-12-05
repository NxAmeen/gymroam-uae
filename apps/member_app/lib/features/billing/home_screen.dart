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
            padding: const EdgeInsets.all(16),
            children: [
              SubscriptionSummary(subscription, plan),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push('/subscription'),
                child: Text(l.mySubscription),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
