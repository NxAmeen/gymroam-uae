import 'dart:math';

import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

import 'providers.dart';

String _newKey() {
  final random = Random.secure();
  final b = List.generate(16, (_) => random.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

/// Scan, check the photo, decide. Nothing is accepted without the server.
class Desk extends ConsumerStatefulWidget {
  const Desk({required this.gymId, super.key});

  final String gymId;

  @override
  ConsumerState<Desk> createState() => _DeskState();
}

class _DeskState extends ConsumerState<Desk> {
  bool _scanning = false;
  bool _busy = false;
  bool _present = false;
  DeskResult? _result;
  Object? _error;

  /// One key per scanned member, so a retried confirm deducts once.
  String _key = '';

  ReceptionRepository get _repository => ref.read(receptionRepositoryProvider);

  Future<void> _run(Future<DeskResult> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await action();
      if (mounted) setState(() => _result = result);
    } catch (error) {
      // The previous result stays, so a failed confirm can be retried.
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onCode(String code) {
    // The camera reports the same code many times; act on the first.
    if (!_scanning) return;
    _scanning = false;
    _key = _newKey();
    _present = false;
    _run(() => _repository.scan(widget.gymId, code));
  }

  void _scanAgain() => setState(() {
    _scanning = true;
    _result = null;
    _error = null;
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_busy) return const StateView.loading();
    final result = _result;
    final error = _error;

    if (result != null && result.isPending) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (result.photoUrl != null)
            Image.network(
              result.photoUrl!,
              // Leaves room for the buttons on a short, sideways phone.
              height: min(280, MediaQuery.sizeOf(context).height * 0.35),
              semanticLabel: result.name,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.broken_image_outlined, size: 96),
            ),
          Text(
            result.name ?? '',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          Text(l.checkPhoto, textAlign: TextAlign.center),
          if (result.needsOverride)
            CheckboxListTile(
              value: _present,
              onChanged: (value) => setState(() => _present = value!),
              title: Text(l.noLocationConfirm),
            ),
          if (error != null)
            Text(checkinError(l, error), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: result.needsOverride && !_present
                ? null
                : () => _run(
                    () => _repository.confirm(
                      result.checkinId!,
                      idempotencyKey: _key,
                      override: result.needsOverride && _present,
                    ),
                  ),
            child: Text(l.acceptVisit),
          ),
          OutlinedButton(
            onPressed: () => _run(() async {
              await _repository.decline(result.checkinId!);
              return const DeskResult(
                result: 'rejected',
                reason: 'STAFF_DECLINED',
              );
            }),
            child: Text(l.declineVisit),
          ),
          // Always a way out, even when the server keeps refusing.
          if (error != null)
            TextButton(onPressed: _scanAgain, child: Text(l.scanNext)),
        ],
      );
    }

    if (result != null || error != null) {
      final accepted = result?.isAccepted ?? false;
      return _Centered([
        Icon(accepted ? Icons.check_circle : Icons.cancel, size: 96),
        Text(
          accepted ? l.checkinAccepted : l.checkinRefused,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        if (!accepted)
          Text(
            error != null
                ? checkinError(l, error)
                : reasonText(l, result!.reason ?? '') ?? l.errorTitle,
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _scanAgain, child: Text(l.scanNext)),
      ]);
    }

    if (_scanning) return ref.watch(cameraProvider)(_onCode);

    return _Centered([
      const Icon(Icons.qr_code_scanner, size: 96),
      const SizedBox(height: 24),
      FilledButton(onPressed: _scanAgain, child: Text(l.scanCode)),
    ]);
  }
}

class _Centered extends StatelessWidget {
  const _Centered(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}
