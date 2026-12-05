import 'package:auth_feature/auth_feature.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'desk.dart';
import 'providers.dart';

class Reception extends ConsumerStatefulWidget {
  const Reception({super.key});

  @override
  ConsumerState<Reception> createState() => _ReceptionState();
}

class _ReceptionState extends ConsumerState<Reception> {
  String? _gymId;

  /// A text prompt followed by a server call and a confirmation message.
  Future<void> _ask(
    String title,
    Future<void> Function(String text) send,
    String done, {
    TextInputType? keyboard,
  }) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var text = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          autofocus: true,
          keyboardType: keyboard,
          onChanged: (value) => text = value.trim(),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.send),
          ),
        ],
      ),
    );
    if (ok != true || text.isEmpty) return;
    try {
      await send(text);
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(checkinError(l, error))));
    }
  }

  List<Widget> _actions(
    BuildContext context,
    List<(String, IconData, VoidCallback)> actions,
  ) => MediaQuery.sizeOf(context).width < compactWidth
      ? [
          PopupMenuButton<VoidCallback>(
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              for (final (label, icon, run) in actions)
                PopupMenuItem(
                  value: run,
                  child: ListTile(leading: Icon(icon), title: Text(label)),
                ),
            ],
          ),
        ]
      : [
          for (final (label, icon, run) in actions)
            IconButton(tooltip: label, icon: Icon(icon), onPressed: run),
        ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final gyms = ref.watch(myGymsProvider);
    final list = gyms.value ?? const <StaffGym>[];
    final gymId = _gymId ?? list.firstOrNull?.id;
    final repository = ref.watch(receptionRepositoryProvider);
    String name(StaffGym gym) => l.localeName == 'ar' ? gym.nameAr : gym.nameEn;

    return Scaffold(
      appBar: AppBar(
        title: list.length > 1
            ? DropdownButton<String>(
                value: gymId,
                isExpanded: true,
                items: [
                  for (final gym in list)
                    DropdownMenuItem(value: gym.id, child: Text(name(gym))),
                ],
                onChanged: (value) => setState(() => _gymId = value),
              )
            : Text(list.isEmpty ? l.scannerTitle : name(list.first)),
        actions: [
          if (gymId != null)
            ..._actions(context, [
              (
                l.todaysVisits,
                Icons.list_alt,
                () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => _Today(gymId))),
              ),
              (
                l.manualRequest,
                Icons.signal_cellular_off,
                () => _ask(
                  l.memberPhone,
                  (phone) => repository.fileManualRequest(gymId, phone),
                  l.manualRequestSent,
                  keyboard: TextInputType.phone,
                ),
              ),
              (
                l.reportIssue,
                Icons.report_outlined,
                () => _ask(
                  l.reportIssue,
                  (text) => repository.reportIssue(gymId, text),
                  l.reportSent,
                ),
              ),
            ]),
          const SignOutButton(),
        ],
      ),
      body: ResponsiveBody(
        child: gyms.when(
          loading: () => const StateView.loading(),
          error: (error, _) => StateView.error(
            error,
            onRetry: () => ref.invalidate(myGymsProvider),
          ),
          // Keyed by gym: switching gyms discards a half-finished check-in.
          data: (_) => gymId == null
              ? StateView.empty(message: l.noGymAssigned)
              : Desk(key: ValueKey(gymId), gymId: gymId),
        ),
      ),
    );
  }
}

class _Today extends ConsumerWidget {
  const _Today(this.gymId);

  final String gymId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.todaysVisits)),
      body: ResponsiveBody(
        child: ref
            .watch(todaysVisitsProvider(gymId))
            .when(
              loading: () => const StateView.loading(),
              error: (error, _) => StateView.error(
                error,
                onRetry: () => ref.invalidate(todaysVisitsProvider(gymId)),
              ),
              data: (visits) => visits.isEmpty
                  ? StateView.empty(message: l.noVisits)
                  : ListView(
                      children: [
                        for (final visit in visits)
                          ListTile(
                            title: Text(
                              material.formatTimeOfDay(
                                TimeOfDay.fromDateTime(
                                  // Dubai is UTC+4 all year.
                                  visit.createdAt.toUtc().add(
                                    const Duration(hours: 4),
                                  ),
                                ),
                              ),
                            ),
                            subtitle: Text(
                              visit.status == 'accepted'
                                  ? l.visitAccepted
                                  : reasonText(l, visit.reason ?? '') ??
                                        l.checkinRefused,
                            ),
                          ),
                      ],
                    ),
            ),
      ),
    );
  }
}
