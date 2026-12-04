import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('English and Arabic have the same keys', () {
    expect(arb('ar').keys.toSet(), arb('en').keys.toSet());
  });

  test('Arabic strings are translated', () {
    final arabic = RegExp(r'[؀-ۿ]');
    for (final entry in arb('ar').entries) {
      if (entry.key == '@@locale' || entry.key == 'appName') continue;
      expect(arabic.hasMatch(entry.value as String), isTrue, reason: entry.key);
    }
  });
}
