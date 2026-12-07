import 'package:auth_feature/auth_feature.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import '../gyms/gyms_screen.dart';
import 'common.dart';

/// Platform administration. Every change is audited by the database.
class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminState();
}

class _AdminState extends ConsumerState<AdminScreen> {
  int _section = 0;
  String _search = '';

  PortalRepository get _repository => ref.read(portalRepositoryProvider);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sections = [
      (l.gyms, Icons.fitness_center),
      (l.members, Icons.people_outline),
      (l.payments, Icons.payments_outlined),
      (l.payouts, Icons.account_balance_outlined),
      (l.plansAdmin, Icons.card_membership),
      (l.fraudFlags, Icons.flag_outlined),
      (l.ticketsTitle, Icons.support_agent),
      (l.auditLog, Icons.history),
    ];
    final drawer = Drawer(
      child: ListView(
        children: [
          for (final (i, (label, icon)) in sections.indexed)
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              selected: i == _section,
              onTap: () {
                Navigator.pop(context);
                setState(() => _section = i);
              },
            ),
        ],
      ),
    );
    if (_section == 0) return GymsScreen(drawer: drawer);
    return Scaffold(
      drawer: drawer,
      appBar: AppBar(
        title: Text(sections[_section].$1),
        actions: const [SignOutButton()],
      ),
      body: KeyedSubtree(key: ValueKey(_section), child: _body(l)),
    );
  }

  Widget _body(AppLocalizations l) => switch (_section) {
    1 => Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: l.searchMembers,
              prefixIcon: const Icon(Icons.search),
            ),
            onSubmitted: (value) => setState(() => _search = value),
          ),
        ),
        Expanded(
          child: RecordList(
            key: ValueKey(_search),
            load: () => _repository.list(PortalList.members, search: _search),
            title: (m) => '${m['full_name'] ?? m['phone'] ?? m['user_id']}',
            subtitle: (m) => [
              m['phone'],
              if (m['role'] != null) l.userRole('${m['role']}'),
              m['plan'],
              m['status'],
              m['visits_left'],
            ].nonNulls.join(' · '),
            actions: (m) => [
              RowAction(l.resetDevice, (_) async {
                await _repository.resetDevice('${m['user_id']}');
                return true;
              }),
              RowAction(l.correctIdentity, (context) async {
                final v = await prompt(context, l.correctIdentity, [
                  (l.genderCode, ''),
                  (l.dateField, ''),
                ]);
                if (v == null ||
                    !const ['female', 'male'].contains(v[0]) ||
                    DateTime.tryParse(v[1]) == null) {
                  return false;
                }
                await _repository.correctIdentity(
                  '${m['user_id']}',
                  v[0],
                  v[1],
                );
                return true;
              }),
            ],
          ),
        ),
      ],
    ),
    2 => RecordList(
      load: () => _repository.list(PortalList.payments),
      title: (p) => '${p['full_name'] ?? ''} · ${money(l, p['amount_fils'])}',
      subtitle: (p) =>
          '${p['status']} · ${money(l, p['refunded_fils'])} · '
          '${when(p['created_at'])}',
      actions: (p) => [
        if (p['status'] == 'paid' || p['status'] == 'part_refunded')
          RowAction(l.refundAction, (context) async {
            final left =
                (p['amount_fils'] as num) - (p['refunded_fils'] as num);
            final values = await prompt(context, l.refundAction, [
              (l.amountAed, (left / 100).toStringAsFixed(2)),
            ]);
            final fils = values == null ? null : parseFils(values[0]);
            if (fils == null) return false;
            await _repository.refund('${p['id']}', fils);
            return true;
          }),
      ],
    ),
    3 => RecordList(
      load: () => _repository.list(PortalList.payouts),
      title: (p) => '${localName(l, p['gyms'])} · ${money(l, p['total_fils'])}',
      subtitle: (p) =>
          '${'${p['period']}'.substring(0, 7)} · ${p['visit_count']} · '
          '${p['status']}',
      header: [
        RowAction(l.runPayouts, (context) async {
          final values = await prompt(context, l.runPayouts, [
            (l.monthField, ''),
          ]);
          if (values == null || !RegExp(r'^\d{4}-\d{2}$').hasMatch(values[0])) {
            return false;
          }
          await _repository.runPayouts('${values[0]}-01');
          return true;
        }),
      ],
      actions: (p) => [
        RowAction(l.viewStatement, (context) async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => StatementPage('${p['id']}'),
            ),
          );
          return false;
        }),
        if (p['status'] == 'draft')
          RowAction(l.approvePayout, (_) async {
            await _repository.setPayoutStatus('${p['id']}', 'approved');
            return true;
          }),
        if (p['status'] == 'approved')
          RowAction(l.markPaid, (_) async {
            await _repository.setPayoutStatus('${p['id']}', 'paid');
            return true;
          }),
      ],
    ),
    4 => RecordList(
      load: () => _repository.list(PortalList.plans),
      title: (p) => localName(l, p),
      subtitle: (p) => [
        if (p['price_fils'] != null) money(l, p['price_fils']),
        // Contract plans have no fixed number of visits.
        p['visits'] == null
            ? l.daysCount('${p['duration_days']}')
            : l.planSummary('${p['visits']}', '${p['duration_days']}'),
        p['active'] == true ? l.statusActive : l.planInactive,
      ].nonNulls.join(' · '),
      actions: (p) => [
        // Contract plans have no list price to edit.
        if (p['price_fils'] != null)
          RowAction(l.editAction, (context) async {
            final values = await prompt(context, localName(l, p), [
              (l.priceAed, ((p['price_fils'] as num) / 100).toStringAsFixed(2)),
              (l.visitsCount, '${p['visits']}'),
            ]);
            if (values == null) return false;
            final price = parseFils(values[0]);
            final visits = int.tryParse(values[1]);
            if (price == null || visits == null || visits <= 0) return false;
            await _repository.savePlan(
              '${p['id']}',
              priceFils: price,
              visits: visits,
            );
            return true;
          }),
        RowAction(p['active'] == true ? l.deactivate : l.activate, (_) async {
          await _repository.setPlanActive('${p['id']}', p['active'] != true);
          return true;
        }),
      ],
    ),
    5 => RecordList(
      load: () => _repository.list(PortalList.fraudFlags),
      title: (f) => '${f['kind']}',
      subtitle: (f) => [
        localName(l, f['gyms']),
        f['user_id'],
        when(f['created_at']),
      ].nonNulls.where((v) => '$v'.isNotEmpty).join(' · '),
      actions: (f) => [
        RowAction(l.resolve, (_) async {
          await _repository.resolveFlag('${f['id']}');
          return true;
        }),
      ],
    ),
    6 => RecordList(
      load: () => _repository.list(PortalList.tickets),
      title: (t) => '${t['body']}',
      subtitle: (t) => [
        t['kind'],
        localName(l, t['gyms']),
        t['status'],
        when(t['created_at']),
      ].where((v) => '$v'.isNotEmpty).join(' · '),
      actions: (t) => [
        if (t['status'] == 'open')
          RowAction(l.startTicket, (_) async {
            await _repository.setTicketStatus('${t['id']}', 'in_progress');
            return true;
          }),
        RowAction(l.closeTicket, (_) async {
          await _repository.setTicketStatus('${t['id']}', 'closed');
          return true;
        }),
      ],
    ),
    _ => RecordList(
      load: () => _repository.list(PortalList.auditLog),
      title: (a) => '${a['action']} · ${a['entity']}',
      subtitle: (a) =>
          '${when(a['created_at'])} · ${a['actor_id'] ?? ''} · '
          '${a['entity_id'] ?? ''}',
    ),
  };
}
