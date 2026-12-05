import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

final portalRepositoryProvider = Provider<PortalRepository>(
  (ref) => throw UnimplementedError('portalRepositoryProvider'),
);

String portalError(AppLocalizations l, Object error) {
  final detail = error is AppFailure ? error.detail ?? '' : '';
  if (detail.contains('BAD_STATUS')) return l.errorBadStatus;
  if (detail.contains('PERIOD_OPEN')) return l.errorPeriodOpen;
  return checkinError(l, error);
}

/// A name column in the reader's language, for gym and plan rows.
String localName(AppLocalizations l, Object? row) {
  if (row is! Map) return '';
  return '${row[l.localeName == 'ar' ? 'name_ar' : 'name_en'] ?? ''}';
}

String money(AppLocalizations l, Object? fils) =>
    formatAed((fils as num?)?.toInt() ?? 0, l.localeName);

/// A database timestamp as a Dubai date and time (UTC+4 all year).
String when(Object? value) {
  if (value == null) return '';
  final at = DateTime.parse('$value').toUtc().add(const Duration(hours: 4));
  return at.toIso8601String().substring(0, 16).replaceFirst('T', ' ');
}

/// Fils from a typed dirham amount, or null if it is not a positive amount.
int? parseFils(String text) {
  final value = double.tryParse(text.trim());
  return value == null || value <= 0 ? null : (value * 100).round();
}

/// A short form. Returns the entered values, or null if dismissed.
Future<List<String>?> prompt(
  BuildContext context,
  String title,
  List<(String label, String initial)> fields,
) {
  final values = [for (final (_, initial) in fields) initial];
  return showDialog<List<String>>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, (label, initial)) in fields.indexed)
            TextFormField(
              key: Key('prompt$i'),
              initialValue: initial,
              decoration: InputDecoration(labelText: label),
              onChanged: (value) => values[i] = value.trim(),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, values),
          child: Text(AppLocalizations.of(context).save),
        ),
      ],
    ),
  );
}

class RowAction {
  const RowAction(this.label, this.run);

  final String label;

  /// Returns false if the user backed out and nothing changed.
  final Future<bool> Function(BuildContext context) run;
}

/// A loaded list with per-row actions. Reloads after anything changes.
class RecordList extends StatefulWidget {
  const RecordList({
    super.key,
    required this.load,
    required this.title,
    this.subtitle,
    this.actions,
    this.header = const [],
  });

  final Future<List<DbRow>> Function() load;
  final String Function(DbRow row) title;
  final String Function(DbRow row)? subtitle;
  final List<RowAction> Function(DbRow row)? actions;

  /// Actions for the whole list.
  final List<RowAction> header;

  @override
  State<RecordList> createState() => _RecordListState();
}

class _RecordListState extends State<RecordList> {
  late Future<List<DbRow>> _rows = widget.load();

  void _reload() => setState(() {
    _rows = widget.load();
  });

  Future<void> _run(RowAction action) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    try {
      if (!await action.run(context)) return;
      messenger.showSnackBar(SnackBar(content: Text(l.done)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(portalError(l, error))));
    }
    if (mounted) _reload();
  }

  Widget _buttons(List<RowAction> actions) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final action in actions)
        OutlinedButton(
          onPressed: () => _run(action),
          child: Text(action.label),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ResponsiveBody(
      maxWidth: 960,
      child: FutureBuilder<List<DbRow>>(
        future: _rows,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const StateView.loading();
          }
          if (snapshot.hasError) {
            return StateView.error(snapshot.error!, onRetry: _reload);
          }
          final rows = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.header.isNotEmpty) _buttons(widget.header),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l.nothingHere, textAlign: TextAlign.center),
                ),
              // Actions sit under the text so rows fit narrow screens.
              for (final row in rows)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Text(
                          widget.title(row),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (widget.subtitle != null)
                          Text(widget.subtitle!(row)),
                        if (widget.actions != null)
                          _buttons(widget.actions!(row)),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Statement lines for one payout, with a CSV copy for accounting.
class StatementPage extends ConsumerWidget {
  const StatementPage(this.payoutId, {super.key});

  final String payoutId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final repository = ref.watch(portalRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.viewStatement)),
      body: RecordList(
        load: () => repository.statement(payoutId),
        title: (row) => money(l, row['payout_fils']),
        subtitle: (row) => '${when(row['at'])} · ${row['visit_cost']}',
        header: [
          RowAction(l.copyCsv, (_) async {
            final rows = await repository.statement(payoutId);
            await Clipboard.setData(ClipboardData(text: statementCsv(rows)));
            return true;
          }),
        ],
      ),
    );
  }
}

String statementCsv(List<DbRow> rows) => [
  'date,time_dubai,visits,payout_aed',
  for (final row in rows)
    '${row['visit_day']},${when(row['at']).split(' ').last},'
        '${row['visit_cost']},'
        '${((row['payout_fils'] as num) / 100).toStringAsFixed(2)}',
].join('\n');
