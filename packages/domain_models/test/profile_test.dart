import 'package:domain_models/domain_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads database column names and role values', () {
    final p = Profile.fromJson({
      'user_id': 'u1',
      'role': 'gym_manager',
      'full_name': 'Sam',
      'dob': '1990-05-01',
      'gender': 'female',
      'emergency_name': 'Ali',
      'emergency_phone': '+971500000000',
    });
    expect(p.role, UserRole.gymManager);
    expect(p.isComplete, isTrue);
    expect(p.hasPhoto, isFalse);
    expect(p.toJson()['full_name'], 'Sam');
  });

  test('a new profile is incomplete', () {
    expect(const Profile(userId: 'u1').isComplete, isFalse);
  });
}
