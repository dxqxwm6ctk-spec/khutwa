import 'package:flutter_test/flutter_test.dart';

import 'package:khutwa_physio/core/format.dart';
import 'package:khutwa_physio/models/provider.dart';
import 'package:khutwa_physio/screens/search/search_screen.dart';

Provider _therapist(String id, {String category = 'back', String gender = 'MALE', double rating = 4.5, int price = 25, String name = 'د. رامي العبادي'}) =>
    Provider.fromJson({
      'userId': id,
      'category': category,
      'gender': gender,
      'rating': rating,
      'price': price,
      'user': {'name': name},
    });

void main() {
  group('filterTherapists', () {
    final all = [
      _therapist('a', category: 'back', rating: 4.9, price: 30),
      _therapist('b', category: 'neuro', gender: 'FEMALE', rating: 4.6, price: 20),
      _therapist('c', category: 'sports', rating: 4.8, price: 25),
    ];
    double? noDistance(Provider _) => null;

    test('matches any of the selected specialties', () {
      final r = filterTherapists(all, '', const SearchFilters(specialties: {'back', 'neuro'}), noDistance);
      expect(r.map((p) => p.id), unorderedEquals(['a', 'b']));
    });

    test('filters by gender', () {
      final r = filterTherapists(all, '', const SearchFilters(gender: 'f'), noDistance);
      expect(r.map((p) => p.id), ['b']);
    });

    test('sorts by price, cheapest first', () {
      final r = filterTherapists(all, '', const SearchFilters(sort: SortOption.price), noDistance);
      expect(r.map((p) => p.id), ['b', 'c', 'a']);
    });

    test('with no distances, "nearest" falls back to rating', () {
      final r = filterTherapists(all, '', const SearchFilters(), noDistance);
      expect(r.map((p) => p.id), ['a', 'c', 'b']);
    });

    test('counts only removable filters as active', () {
      expect(const SearchFilters(specialties: {'back'}, gender: 'm', sort: SortOption.price).activeCount, 2);
    });
  });

  group('names', () {
    test('initials skip a title', () {
      expect(initialsOf('د. رامي العبادي'), 'رع');
      expect(initialsOf('Dr. Lina Nimri'), 'LN');
      expect(_therapist('x').initials.ar, 'رع');
    });

    test('first name skips a title', () {
      expect(firstNameOf('د. رامي العبادي'), 'رامي');
      expect(firstNameOf('Omar'), 'Omar');
    });
  });

  group('format', () {
    test('money has two decimals', () => expect(money(25), '25.00'));

    test('times use a 12-hour clock with the locale suffix', () {
      expect(clockTime(DateTime(2026, 9, 29, 16), true), '4:00 م');
      expect(clockTime(DateTime(2026, 9, 29, 9, 30), false), '9:30 AM');
      expect(clockTime(DateTime(2026, 9, 29, 12), false), '12:00 PM');
    });

    test('relative day', () {
      final now = DateTime(2026, 9, 26, 10);
      expect(relativeDay(DateTime(2026, 9, 26, 18), true, now: now), 'اليوم');
      expect(relativeDay(DateTime(2026, 9, 27, 9), false, now: now), 'Tomorrow');
      expect(relativeDay(DateTime(2026, 9, 29, 9), true, now: now), '29 أيلول');
    });

    test('booking reference is KH- and the last six characters of the id', () {
      expect(bookingRef('cmuii6c2t0007ti9voggpv4mm'), 'KH-GPV4MM');
      expect(bookingRef(''), '—');
    });
  });
}
