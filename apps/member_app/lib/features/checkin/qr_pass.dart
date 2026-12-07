import 'dart:async';
import 'dart:math';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:domain_models/domain_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../billing/providers.dart';
import '../discovery/domain/location_service.dart';
import '../discovery/presentation/providers.dart';
import '../push/push.dart';
import 'providers.dart';

/// Codes live 30 seconds on the server; replace them a little earlier.
const passRefresh = Duration(seconds: 25);

class QrPassView extends ConsumerStatefulWidget {
  const QrPassView({super.key});

  @override
  ConsumerState<QrPassView> createState() => _QrPassViewState();
}

class _QrPassViewState extends ConsumerState<QrPassView> {
  Timer? _timer;
  QrPass? _pass;
  Object? _error;
  bool _visible = false;
  late final Future<void> Function(bool) _brightness;

  @override
  void initState() {
    super.initState();
    _brightness = ref.read(brightnessProvider);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hidden tabs have tickers off: no codes are requested while out of sight.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    _brightness(visible);
    _timer?.cancel();
    if (!visible) {
      _pass = null;
      return;
    }
    _timer = Timer.periodic(passRefresh, (_) {
      // The visit may have just been accepted, so the balance may be stale.
      ref.invalidate(subscriptionProvider);
      _refresh();
    });
    _refresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_visible) _brightness(false);
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final deviceId = await ref.read(deviceIdProvider.future);
      if (!mounted) return;
      ({double lat, double lng})? here;
      try {
        here = await ref.read(locationServiceProvider).current();
      } on LocationUnavailable {
        // Allowed: reception confirms the member is present instead.
      }
      if (!mounted) return;
      final pass = await ref
          .read(checkinRepositoryProvider)
          .issuePass(
            deviceId: deviceId,
            platform: ref.read(platformNameProvider),
            lat: here?.lat,
            lng: here?.lng,
          );
      if (mounted) {
        if (_pass == null) ref.read(phoneBoundProvider.notifier).bound();
        setState(() {
          _pass = pass;
          _error = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _pass = null;
          _error = error;
        });
      }
    }
  }

  Future<void> _useThisPhone() async {
    try {
      final deviceId = await ref.read(deviceIdProvider.future);
      if (!mounted) return;
      await ref
          .read(checkinRepositoryProvider)
          .useThisDevice(
            deviceId: deviceId,
            platform: ref.read(platformNameProvider),
          );
      if (mounted) await _refresh();
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final error = _error;
    if (error != null) {
      final detail = error is AppFailure ? error.detail ?? '' : '';
      final offline = error is AppFailure && error.kind == FailureKind.network;
      return Column(
        children: [
          Text(
            offline ? l.offlineBody : checkinError(l, error),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          if (detail.contains('WRONG_DEVICE'))
            FilledButton(onPressed: _useThisPhone, child: Text(l.useThisPhone)),
          OutlinedButton(onPressed: _refresh, child: Text(l.retry)),
        ],
      );
    }
    final pass = _pass;
    if (pass == null) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l.loading),
      );
    }
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, box) => Center(
            // White behind the code in both themes, or scanners cannot read it.
            child: ColoredBox(
              color: Colors.white,
              child: QrImageView(
                key: ValueKey(pass.token),
                data: pass.token,
                size: min(
                  min(box.maxWidth, 320),
                  max(180, MediaQuery.sizeOf(context).height * 0.45),
                ),
                padding: const EdgeInsets.all(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(l.qrHint, textAlign: TextAlign.center),
      ],
    );
  }
}
