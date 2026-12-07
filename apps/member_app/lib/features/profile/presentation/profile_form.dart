import 'package:auth_feature/auth_feature.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).profileSetupTitle)),
    body: ResponsiveBody(child: const SafeArea(child: ProfileForm())),
  );
}

class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({super.key});

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  final _form = GlobalKey<FormState>();
  late Profile _profile = ref.read(sessionProvider).value!.profile!;
  late final _name = TextEditingController(text: _profile.fullName);
  late final _contact = TextEditingController(text: _profile.emergencyName);
  late final _number = TextEditingController(text: _profile.emergencyPhone);
  bool _busy = false;

  // Once saved, only an administrator can change these two.
  late final bool _dobLocked = _profile.dob != null;
  late final bool _genderLocked = _profile.gender != null;

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    _number.dispose();
    super.dispose();
  }

  /// Runs an action and reports a failure in a snack bar.
  Future<void> _run(Future<void> Function() action) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(failureText(l, error))));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _pickPhoto() => _run(() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 80,
    );
    if (file == null) return;
    final path = await ref
        .read(profileRepositoryProvider)
        .uploadPhoto(_profile.userId, await file.readAsBytes());
    _profile = _profile.copyWith(photoPath: path);
  });

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await _run(() async {
      await ref
          .read(profileRepositoryProvider)
          .save(
            _profile.copyWith(
              fullName: _name.text.trim(),
              emergencyName: _contact.text.trim(),
              emergencyPhone: _number.text.trim(),
            ),
          );
      messenger.showSnackBar(SnackBar(content: Text(l.saved)));
      ref.invalidate(sessionProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget field(
      String key,
      TextEditingController controller,
      String label, [
      TextInputType? keyboard,
    ]) => TextFormField(
      key: Key(key),
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(labelText: label),
      validator: (v) => (v ?? '').trim().isEmpty ? l.required : null,
    );

    return Form(
      key: _form,
      child: SingleChildScrollView(
        // Room at the end so Save clears the raised check-in button.
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 72),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : _pickPhoto,
              icon: Icon(
                _profile.hasPhoto ? Icons.check_circle : Icons.add_a_photo,
              ),
              label: Text(l.addPhoto),
            ),
            Text(l.photoNote),
            field('fullName', _name, l.fullName),
            FormField<DateTime>(
              initialValue: _profile.dob,
              validator: (dob) {
                if (dob == null) return l.required;
                return isAdult(dob, DateTime.now()) ? null : l.mustBeAdult;
              },
              builder: (state) => InputDecorator(
                decoration: InputDecoration(
                  labelText: l.dateOfBirth,
                  errorText: state.errorText,
                ),
                child: TextButton(
                  key: const Key('dob'),
                  onPressed: _dobLocked
                      ? null
                      : () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: state.value ?? DateTime(1995),
                            firstDate: DateTime(1920),
                            lastDate: DateTime.now(),
                          );
                          if (picked == null) return;
                          final dob = DateTime.utc(
                            picked.year,
                            picked.month,
                            picked.day,
                          );
                          _profile = _profile.copyWith(dob: dob);
                          state.didChange(dob);
                        },
                  child: Text(
                    state.value == null
                        ? l.selectDate
                        : MaterialLocalizations.of(context)
                              .formatShortDate(state.value!),
                  ),
                ),
              ),
            ),
            FormField<Gender>(
              initialValue: _profile.gender,
              validator: (g) => g == null ? l.required : null,
              builder: (state) => InputDecorator(
                decoration: InputDecoration(
                  labelText: l.gender,
                  errorText: state.errorText,
                ),
                child: SegmentedButton<Gender>(
                  emptySelectionAllowed: true,
                  segments: [
                    ButtonSegment(value: Gender.female, label: Text(l.female)),
                    ButtonSegment(value: Gender.male, label: Text(l.male)),
                  ],
                  selected: {?state.value},
                  onSelectionChanged: _genderLocked
                      ? null
                      : (set) {
                          _profile = _profile.copyWith(gender: set.firstOrNull);
                          state.didChange(set.firstOrNull);
                        },
                ),
              ),
            ),
            if (_dobLocked || _genderLocked) Text(l.lockedFields),
            field('emergencyName', _contact, l.emergencyName),
            field(
              'emergencyPhone',
              _number,
              l.emergencyPhone,
              TextInputType.phone,
            ),
            FilledButton(
              key: const Key('saveProfile'),
              onPressed: _busy ? null : _save,
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
