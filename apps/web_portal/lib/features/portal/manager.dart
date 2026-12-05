import 'package:auth_feature/auth_feature.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class ManagerScreen extends ConsumerStatefulWidget {
  const ManagerScreen({super.key});

  @override
  ConsumerState<ManagerScreen> createState() => _ManagerState();
}

class _ManagerState extends ConsumerState<ManagerScreen> {
  late Future<List<DbRow>> _gyms = ref.read(portalRepositoryProvider).myGyms();
  String? _gymId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FutureBuilder<List<DbRow>>(
      future: _gyms,
      builder: (context, snapshot) {
        final gyms = snapshot.data ?? const <DbRow>[];
        final done = snapshot.connectionState == ConnectionState.done;
        if (!done || snapshot.hasError || gyms.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: Text(l.portalManager),
              actions: const [SignOutButton()],
            ),
            body: !done
                ? const StateView.loading()
                : snapshot.hasError
                ? StateView.error(
                    snapshot.error!,
                    onRetry: () => setState(() {
                      _gyms = ref.read(portalRepositoryProvider).myGyms();
                    }),
                  )
                : StateView.empty(message: l.noGymAssigned),
          );
        }
        final gym = gyms.firstWhere(
          (g) => g['id'] == _gymId,
          orElse: () => gyms.first,
        );
        final id = '${gym['id']}';
        return DefaultTabController(
          length: 5,
          child: Scaffold(
            appBar: AppBar(
              title: gyms.length > 1
                  ? DropdownButton<String>(
                      value: id,
                      isExpanded: true,
                      items: [
                        for (final g in gyms)
                          DropdownMenuItem(
                            value: '${g['id']}',
                            child: Text(localName(l, g)),
                          ),
                      ],
                      onChanged: (value) => setState(() => _gymId = value),
                    )
                  : Text(localName(l, gym)),
              actions: const [SignOutButton()],
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: l.dashboard),
                  Tab(text: l.gymProfile),
                  Tab(text: l.staffTitle),
                  Tab(text: l.visitsTitle),
                  Tab(text: l.payouts),
                ],
              ),
            ),
            body: TabBarView(
              key: ValueKey(id),
              children: [
                _dashboard(l, id),
                _profile(l, gym),
                _staff(l, id),
                _visits(l, id),
                _payouts(l, id),
              ],
            ),
          ),
        );
      },
    );
  }

  PortalRepository get _repository => ref.read(portalRepositoryProvider);

  Widget _dashboard(AppLocalizations l, String id) => RecordList(
    load: () async {
      final summary = await _repository.gymSummary(id);
      return [
        {'label': l.todayCount, 'value': '${summary['today']}'},
        {'label': l.monthCount, 'value': '${summary['month']}'},
        {'label': l.monthEarned, 'value': money(l, summary['month_fils'])},
      ];
    },
    title: (row) => '${row['value']}',
    subtitle: (row) => '${row['label']}',
  );

  /// One list holding hours and every rule, with the ways to add them.
  Widget _profile(AppLocalizations l, DbRow gym) {
    final id = '${gym['id']}';
    RowAction slot(String label, String kind) =>
        RowAction(label, (context) async {
          final v = await prompt(context, label, [
            (l.opensAt, ''),
            (l.closesAt, ''),
          ]);
          if (v == null || v.any((t) => t.isEmpty)) return false;
          await _repository.addRule(id, {
            'kind': kind,
            'starts': v[0],
            'ends': v[1],
          });
          return true;
        });

    return RecordList(
      load: () async {
        final hours = await _repository.gymHours(id);
        final rules = await _repository.gymRules(id);
        return [
          if (hours.isNotEmpty)
            {
              'label': l.openingDaily,
              'detail': '${hours.first['opens']} - ${hours.first['closes']}',
            },
          for (final r in rules)
            {
              'id': r['id'],
              'label': switch (r['kind']) {
                'women_only' => l.ruleWomen,
                'men_only' => l.ruleMen,
                'blackout' => l.ruleBlackout,
                _ => l.ruleCapacity,
              },
              'detail': [
                r['on_date'],
                r['starts'],
                r['ends'],
                r['hourly_capacity'],
              ].nonNulls.join(' · '),
            },
        ];
      },
      title: (row) => '${row['label']}',
      subtitle: (row) => '${row['detail']}',
      actions: (row) => [
        if (row['id'] != null)
          RowAction(l.removeAction, (_) async {
            await _repository.removeRule('${row['id']}');
            return true;
          }),
      ],
      header: [
        RowAction(l.editGym, (context) async {
          final v = await prompt(context, l.editGym, [
            (l.nameEn, '${gym['name_en']}'),
            (l.nameAr, '${gym['name_ar']}'),
          ]);
          if (v == null || v.any((t) => t.isEmpty)) return false;
          await _repository.saveGymProfile(id, nameEn: v[0], nameAr: v[1]);
          if (mounted) {
            setState(() {
              _gyms = _repository.myGyms();
            });
          }
          return true;
        }),
        RowAction(l.openingDaily, (context) async {
          final v = await prompt(context, l.openingDaily, [
            (l.opensAt, '06:00'),
            (l.closesAt, '23:00'),
          ]);
          if (v == null || v.any((t) => t.isEmpty)) return false;
          await _repository.setDailyHours(id, v[0], v[1]);
          return true;
        }),
        RowAction(l.addBlackout, (context) async {
          final v = await prompt(context, l.addBlackout, [(l.dateField, '')]);
          // Without a date this would block every day.
          if (v == null || DateTime.tryParse(v[0]) == null) return false;
          await _repository.addRule(id, {'kind': 'blackout', 'on_date': v[0]});
          return true;
        }),
        RowAction(l.addCapacity, (context) async {
          final v = await prompt(context, l.addCapacity, [
            (l.capacityField, ''),
          ]);
          final capacity = v == null ? null : int.tryParse(v[0]);
          if (capacity == null || capacity < 0) return false;
          await _repository.addRule(id, {
            'kind': 'capacity',
            'hourly_capacity': capacity,
          });
          return true;
        }),
        slot(l.addWomenSlot, 'women_only'),
        slot(l.addMenSlot, 'men_only'),
      ],
    );
  }

  Widget _staff(AppLocalizations l, String id) => RecordList(
    load: () => _repository.staff(id),
    title: (s) => '${s['full_name'] ?? s['phone'] ?? ''}',
    subtitle: (s) => [
      s['phone'],
      s['role'],
      s['active'] == true ? l.activate : l.deactivate,
    ].nonNulls.join(' · '),
    // Managers are appointed by the platform; only reception staff change here.
    actions: (s) => [
      if (s['role'] == 'staff')
        RowAction(s['active'] == true ? l.deactivate : l.activate, (_) async {
          await _repository.setStaffActive('${s['id']}', s['active'] != true);
          return true;
        }),
    ],
    header: [
      RowAction(l.addStaffAction, (context) async {
        final v = await prompt(context, l.addStaffAction, [
          (l.memberPhone, ''),
        ]);
        if (v == null || v[0].isEmpty) return false;
        await _repository.addStaff(id, v[0]);
        return true;
      }),
    ],
  );

  /// The last 30 days.
  Widget _visits(AppLocalizations l, String id) {
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    final today = DateTime.now().toUtc().add(const Duration(hours: 4));
    return RecordList(
      load: () => _repository.visits(
        id,
        day(today.subtract(const Duration(days: 30))),
        day(today),
      ),
      title: (v) => when(v['at']),
      subtitle: (v) => v['status'] == 'accepted'
          ? '${l.visitAccepted} · ${money(l, v['payout_fils'])}'
          : reasonText(l, '${v['reason']}') ?? l.checkinRefused,
    );
  }

  Widget _payouts(AppLocalizations l, String id) => RecordList(
    load: () => _repository.gymPayouts(id),
    title: (p) =>
        '${'${p['period']}'.substring(0, 7)} · '
        '${money(l, p['total_fils'])}',
    subtitle: (p) => '${p['visit_count']} · ${p['status']}',
    actions: (p) => [
      RowAction(l.viewStatement, (context) async {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => StatementPage('${p['id']}')),
        );
        return false;
      }),
    ],
  );
}
