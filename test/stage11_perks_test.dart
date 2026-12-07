import 'package:flutter_test/flutter_test.dart';
import 'package:el_gato_coffee/models/perk.dart';

void main() {
  test('Rewards unlock only at the correct milestones', () {
    expect(const PerkStatus(2, false, {}).available, isEmpty);
    expect(const PerkStatus(3, false, {}).available.map((r) => r.code), [
      'passport5',
    ]);
    expect(
      const PerkStatus(5, false, {'passport5'}).available.map((r) => r.code),
      ['passport_drip'],
    );
    expect(const PerkStatus(10, true, {}).available.length, 4);
  });
  test('Redeemed birthday reward is not offered twice', () {
    expect(const PerkStatus(0, true, {'birthday_drip'}).available, isEmpty);
  });
  test('Perk response parses JSON safely', () {
    final status = PerkStatus.fromJson({
      'stamps': 5,
      'birthday': true,
      'redeemed': ['passport5'],
    });
    expect(status.available.map((r) => r.code), [
      'passport_drip',
      'birthday_drip',
    ]);
  });
}
