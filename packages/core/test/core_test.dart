import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final dob = DateTime.utc(2008, 12, 5);

  test('18th birthday starts at Dubai midnight, not UTC midnight', () {
    expect(isAdult(dob, DateTime.utc(2026, 12, 4, 19, 59)), isFalse);
    expect(isAdult(dob, DateTime.utc(2026, 12, 4, 20, 0)), isTrue);
  });

  test('29 February birthday counts from 28 February', () {
    final leap = DateTime.utc(2008, 2, 29);
    expect(isAdult(leap, DateTime.utc(2026, 2, 27, 12)), isFalse);
    expect(isAdult(leap, DateTime.utc(2026, 2, 28, 12)), isTrue);
  });

  test('fils are formatted as dirhams', () {
    expect(formatAed(17900, 'en'), 'AED 179.00');
    expect(formatAed(123456, 'en'), 'AED 1,234.56');
    expect(formatAed(29900, 'ar'), '299.00 د.إ');
  });

  test('config is unconfigured when a value is missing', () {
    expect(
      const AppConfig(supabaseUrl: 'x', supabaseKey: '').isConfigured,
      isFalse,
    );
  });
}
