import 'package:domain_models/domain_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads a search result row', () {
    final gym = Gym.fromJson({
      'id': 'g1',
      'name_en': 'A',
      'name_ar': 'ب',
      'emirate': 'umm_al_quwain',
      'city': 'c',
      'area': 'a',
      'lat': 25,
      'lng': 55.5,
      'tier': 'premium',
      'visit_cost': 2,
      'distance_m': 120,
      'open_now': true,
    });
    expect(gym.emirate, Emirate.ummAlQuwain);
    expect(gym.distanceM, 120.0);
    expect(gym.payoutFils, isNull);
    expect(gym.toJson()['name_en'], 'A');
  });
}
