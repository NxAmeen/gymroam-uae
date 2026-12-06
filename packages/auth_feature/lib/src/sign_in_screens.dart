import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';

/// Runs one auth action at a time and shows its failure.
mixin _Submit<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool busy = false;
  String? message;

  Future<void> submit(Future<void> Function() action) async {
    final l = AppLocalizations.of(context);
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await action();
    } catch (error) {
      message = failureText(l, error);
    }
    if (mounted) setState(() => busy = false);
  }
}

class _FormPage extends StatelessWidget {
  const _FormPage({
    required this.title,
    required this.formKey,
    required this.children,
    this.subtitle,
    this.message,
  });

  final String title;
  final String? subtitle;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final String? message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Reveal(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        const BrandMark(size: 60),
                        const SizedBox(height: 8),
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                  ...children,
                  if (message != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        message!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({
    super.key,
    this.allowSignUp = true,
    this.onPhone,
    this.showSocial = true,
  });

  final bool allowSignUp;
  final bool showSocial;
  final VoidCallback? onPhone;

  @override
  ConsumerState<SignInScreen> createState() => _SignInState();
}

class _SignInState extends ConsumerState<SignInScreen> with _Submit {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submitEmail(bool signUp) {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final auth = ref.read(authRepositoryProvider);
    submit(() async {
      if (signUp) {
        if (await auth.signUpWithEmail(_email.text.trim(), _password.text)) {
          message = l.checkEmail;
        }
      } else {
        await auth.signInWithEmail(_email.text.trim(), _password.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = ref.read(authRepositoryProvider);
    return _FormPage(
      title: l.welcomeBack,
      subtitle: l.signInSubtitle,
      formKey: _form,
      message: message,
      children: [
        TextFormField(
          key: const Key('email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(
            labelText: l.email,
            prefixIcon: const Icon(LucideIcons.mail, size: 20),
          ),
          validator: (v) => (v ?? '').contains('@') ? null : l.invalidEmail,
        ),
        TextFormField(
          key: const Key('password'),
          controller: _password,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: l.password,
            prefixIcon: const Icon(LucideIcons.lock, size: 20),
          ),
          validator: (v) => (v ?? '').length >= 8 ? null : l.passwordTooShort,
        ),
        FilledButton(
          key: const Key('signIn'),
          onPressed: busy ? null : () => _submitEmail(false),
          child: Text(l.signIn),
        ),
        if (widget.allowSignUp)
          TextButton(
            onPressed: busy ? null : () => _submitEmail(true),
            child: Text(l.signUp),
          ),
        if (widget.onPhone != null || widget.showSocial)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              spacing: 12,
              children: [
                const Expanded(child: Divider()),
                Text(
                  l.orContinueWith,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
          ),
        if (widget.onPhone != null)
          OutlinedButton.icon(
            icon: const Icon(LucideIcons.phone, size: 18),
            onPressed: widget.onPhone,
            label: Text(l.continueWithPhone),
          ),
        if (widget.showSocial) ...[
          OutlinedButton(
            onPressed: busy
                ? null
                : () => submit(
                    () => auth.signInWithProvider(SocialProvider.google),
                  ),
            child: Text(l.continueWithGoogle),
          ),
          OutlinedButton(
            onPressed: busy
                ? null
                : () => submit(
                    () => auth.signInWithProvider(SocialProvider.apple),
                  ),
            child: Text(l.continueWithApple),
          ),
        ],
      ],
    );
  }
}

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneState();
}

class _PhoneState extends ConsumerState<PhoneScreen> with _Submit {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController(text: '+971');
  final _code = TextEditingController();
  String? _sentTo;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final auth = ref.read(authRepositoryProvider);
    return _FormPage(
      title: l.phoneTitle,
      formKey: _form,
      message: message,
      children: [
        TextFormField(
          key: const Key('phone'),
          controller: _phone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: l.phoneNumber,
            prefixIcon: const Icon(LucideIcons.phone, size: 20),
          ),
          validator: (v) => RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(v ?? '')
              ? null
              : l.invalidPhone,
        ),
        if (_sentTo != null)
          TextFormField(
            key: const Key('code'),
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(labelText: l.code),
          ),
        if (_sentTo != null)
          FilledButton(
            onPressed: busy
                ? null
                : () => submit(
                    () => auth.verifyPhoneOtp(_sentTo!, _code.text.trim()),
                  ),
            child: Text(l.verify),
          ),
        OutlinedButton(
          onPressed: busy
              ? null
              : () {
                  if (!_form.currentState!.validate()) return;
                  submit(() async {
                    await auth.sendPhoneOtp(_phone.text);
                    _sentTo = _phone.text;
                  });
                },
          child: Text(l.sendCode),
        ),
        TextButton(
          onPressed: widget.onBack ?? () => submit(auth.signOut),
          child: Text(widget.onBack == null ? l.signOut : l.signIn),
        ),
      ],
    );
  }
}
