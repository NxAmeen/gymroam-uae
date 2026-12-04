import 'package:domain_models/domain_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_client/supabase_client.dart';

void main() {
  test('only chosen filters are sent, with database names', () {
    expect(searchBody(const GymFilter()), isEmpty);
    expect(
      searchBody(
        const GymFilter(
          query: '  deira ',
          emirate: Emirate.rasAlKhaimah,
          tier: GymTier.premium,
          openNow: true,
        ),
      ),
      {
        'query': 'deira',
        'emirate': 'ras_al_khaimah',
        'tier': 'premium',
        'open_now': true,
      },
    );
  });
}
