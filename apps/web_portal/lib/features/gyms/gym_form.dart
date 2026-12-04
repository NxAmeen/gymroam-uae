import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';

class GymForm extends ConsumerStatefulWidget {
  const GymForm({super.key, this.gym});

  final Gym? gym;

  @override
  ConsumerState<GymForm> createState() => _GymFormState();
}

class _GymFormState extends ConsumerState<GymForm> {
  final _form = GlobalKey<FormState>();
  late final _fields = {
    'nameEn': widget.gym?.nameEn,
    'nameAr': widget.gym?.nameAr,
    'city': widget.gym?.city,
    'area': widget.gym?.area,
    'lat': widget.gym?.lat.toString(),
    'lng': widget.gym?.lng.toString(),
    'payout': widget.gym?.payoutFils == null
        ? null
        : (widget.gym!.payoutFils! / 100).toStringAsFixed(2),
    'opens': null,
    'closes': null,
  }.map((k, v) => MapEntry(k, TextEditingController(text: v)));
  late Emirate _emirate = widget.gym?.emirate ?? Emirate.dubai;
  late GymTier _tier = widget.gym?.tier ?? GymTier.standard;
  late bool _womenOnly = widget.gym?.womenOnly ?? false;
  late final Set<String> _amenities = {...?widget.gym?.amenities};
  // Kept after a first save so a retry updates instead of creating twice.
  late String _id = widget.gym?.id ?? '';
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  String _text(String key) => _fields[key]!.text.trim();

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = ref.read(adminGymRepositoryProvider);
    setState(() => _busy = true);
    try {
      _id = await repository.save(
        Gym(
          id: _id,
          nameEn: _text('nameEn'),
          nameAr: _text('nameAr'),
          emirate: _emirate,
          city: _text('city'),
          area: _text('area'),
          lat: double.parse(_text('lat')),
          lng: double.parse(_text('lng')),
          tier: _tier,
          payoutFils: (double.parse(_text('payout')) * 100).round(),
          womenOnly: _womenOnly,
          amenities: _amenities.toList(),
        ),
      );
      if (_text('opens').isNotEmpty) {
        await repository.setHours(_id, [
          for (var day = 1; day <= 7; day++)
            GymHours(
              weekday: day,
              opens: _text('opens'),
              closes: _text('closes'),
            ),
        ]);
      }
      navigator.pop(true);
      return;
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '$error'.contains('OUTSIDE_UAE')
                ? l.outsideUae
                : failureText(l, error),
          ),
        ),
      );
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final time = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
    String? required(String? v) => (v ?? '').trim().isEmpty ? l.required : null;
    String? number(String? v) =>
        double.tryParse((v ?? '').trim()) == null ? l.invalidNumber : null;
    String? money(String? v) =>
        (double.tryParse((v ?? '').trim()) ?? -1) < 0 ? l.invalidNumber : null;
    String? hour(String? v) {
      final bothEmpty = _text('opens').isEmpty && _text('closes').isEmpty;
      return bothEmpty || time.hasMatch(v ?? '') ? null : l.invalidTime;
    }

    Widget field(
      String key,
      String label,
      String? Function(String?) validator,
    ) => TextFormField(
      key: Key(key),
      controller: _fields[key],
      decoration: InputDecoration(labelText: label),
      validator: validator,
    );

    return Scaffold(
      appBar: AppBar(title: Text(widget.gym == null ? l.addGym : l.editGym)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  field('nameEn', l.nameEn, required),
                  field('nameAr', l.nameAr, required),
                  DropdownButtonFormField<Emirate>(
                    initialValue: _emirate,
                    decoration: InputDecoration(labelText: l.emirate),
                    items: [
                      for (final e in Emirate.values)
                        DropdownMenuItem(
                          value: e,
                          child: Text(emirateName(l, e)),
                        ),
                    ],
                    onChanged: (e) => _emirate = e!,
                  ),
                  field('city', l.city, required),
                  field('area', l.area, required),
                  field('lat', l.latitude, number),
                  field('lng', l.longitude, number),
                  SegmentedButton<GymTier>(
                    segments: [
                      for (final t in GymTier.values)
                        ButtonSegment(value: t, label: Text(tierName(l, t))),
                    ],
                    selected: {_tier},
                    onSelectionChanged: (s) => setState(() => _tier = s.first),
                  ),
                  field('payout', l.payoutAed, money),
                  SwitchListTile(
                    title: Text(l.ruleWomenGym),
                    value: _womenOnly,
                    onChanged: (v) => setState(() => _womenOnly = v),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final code in amenityCodes)
                        FilterChip(
                          label: Text(amenityName(l, code)),
                          selected: _amenities.contains(code),
                          onSelected: (on) => setState(
                            () => on
                                ? _amenities.add(code)
                                : _amenities.remove(code),
                          ),
                        ),
                    ],
                  ),
                  Text(l.hoursNote),
                  field('opens', l.opensAt, hour),
                  field('closes', l.closesAt, hour),
                  FilledButton(
                    key: const Key('saveGym'),
                    onPressed: _busy ? null : _save,
                    child: Text(l.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
