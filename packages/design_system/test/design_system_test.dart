import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.dark(),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: Scaffold(body: child),
);

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  test('text and button colours meet 4.5:1 in both themes', () {
    for (final theme in [AppTheme.dark(), AppTheme.light()]) {
      final c = theme.colorScheme;
      expect(contrast(c.onSurface, c.surface), greaterThanOrEqualTo(4.5));
      expect(contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('buttons are at least 48 high', (tester) async {
    await tester.pumpWidget(
      host(FilledButton(onPressed: () {}, child: const Text('x'))),
    );
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('loading, empty, offline and error states render', (
    tester,
  ) async {
    await tester.pumpWidget(host(const StateView.loading()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(host(const StateView.empty(message: 'none')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('none'), findsOneWidget);

    var retried = false;
    await tester.pumpWidget(
      host(
        StateView.error(
          const AppFailure(FailureKind.network),
          onRetry: () => retried = true,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('You are offline'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);

    await tester.pumpWidget(host(StateView.error(Exception(), onRetry: () {})));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Something went wrong'), findsOneWidget);
  });
}
