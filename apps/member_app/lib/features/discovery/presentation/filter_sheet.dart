import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

Future<GymFilter?> showFilterSheet(BuildContext context, GymFilter filter) =>
    showModalBottomSheet<GymFilter>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(filter),
    );

class _FilterSheet extends StatefulWidget {
  const _FilterSheet(this.initial);

  final GymFilter initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late GymFilter _filter = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget group(String title, List<Widget> chips) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        Wrap(spacing: 8, runSpacing: 4, children: chips),
      ],
    );
    Widget choice(String label, bool selected, GymFilter next) => ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = next),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            group(l.emirate, [
              choice(
                l.all,
                _filter.emirate == null,
                _filter.copyWith(emirate: null),
              ),
              for (final e in Emirate.values)
                choice(
                  emirateName(l, e),
                  _filter.emirate == e,
                  _filter.copyWith(emirate: e),
                ),
            ]),
            group(l.tier, [
              choice(l.all, _filter.tier == null, _filter.copyWith(tier: null)),
              for (final t in GymTier.values)
                choice(
                  tierName(l, t),
                  _filter.tier == t,
                  _filter.copyWith(tier: t),
                ),
            ]),
            group(l.amenities, [
              for (final code in amenityCodes)
                FilterChip(
                  label: Text(amenityName(l, code)),
                  selected: _filter.amenities.contains(code),
                  onSelected: (on) => setState(
                    () => _filter = _filter.copyWith(
                      amenities: on
                          ? {..._filter.amenities, code}
                          : _filter.amenities.difference({code}),
                    ),
                  ),
                ),
            ]),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_filter),
              child: Text(l.apply),
            ),
          ],
        ),
      ),
    );
  }
}
