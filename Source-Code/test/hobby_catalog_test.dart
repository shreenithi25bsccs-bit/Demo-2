import 'package:flutter_test/flutter_test.dart';
import 'package:hobby_hunt/data/hobby_catalog.dart';

void main() {
  test('catalog has 12 curated hobbies', () {
    expect(hobbyCatalog.length, 12);
    expect(hobbyCatalog.map((h) => h.id).toSet().length, 12);
  });

  test('every hobby has a 7-day plan and at least 2 cheap starter items', () {
    for (final hobby in hobbyCatalog) {
      expect(hobby.challengeDays, hasLength(7), reason: '${hobby.id} plan length');
      expect(hobby.starterList.length, greaterThanOrEqualTo(2), reason: '${hobby.id} starter list');
      expect(hobby.minutesPerDay, lessThanOrEqualTo(30), reason: '${hobby.id} minutes');
      expect(findHobbyById(hobby.id)?.name, hobby.name);
    }
  });
}
