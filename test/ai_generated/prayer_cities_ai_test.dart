import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/prayer/domain/prayer_cities.dart';
import 'package:future_os/features/prayer/domain/prayer_calc.dart';

void main() {
  group('PrayerCity', () {
    test('constructor sets all fields', () {
      const city = PrayerCity('Test', 'اختبار', 1.5, 2.5, PrayerMethod.mwl);
      expect(city.en, 'Test');
      expect(city.ar, 'اختبار');
      expect(city.lat, 1.5);
      expect(city.lng, 2.5);
      expect(city.method, PrayerMethod.mwl);
    });

    test('name returns English for non-ar languageTag', () {
      const city = PrayerCity('Test', 'اختبار', 0, 0, PrayerMethod.mwl);
      expect(city.name('en'), 'Test');
      expect(city.name('fr'), 'Test');
      expect(city.name(''), 'Test');
    });

    test('name returns Arabic for ar languageTag', () {
      const city = PrayerCity('Test', 'اختبار', 0, 0, PrayerMethod.mwl);
      expect(city.name('ar'), 'اختبار');
    });

    test('id returns English name', () {
      const city = PrayerCity('TestCity', 'مدينة', 0, 0, PrayerMethod.mwl);
      expect(city.id, 'TestCity');
    });

    test('equality works for same values', () {
      const city1 = PrayerCity('A', 'ب', 1.0, 2.0, PrayerMethod.mwl);
      const city2 = PrayerCity('A', 'ب', 1.0, 2.0, PrayerMethod.mwl);
      expect(city1, city2);
    });
  });

  group('prayerCities list', () {
    test('is not empty', () {
      expect(prayerCities, isNotEmpty);
    });

    test('all cities have valid coordinates', () {
      for (final city in prayerCities) {
        expect(city.lat, greaterThanOrEqualTo(-90.0));
        expect(city.lat, lessThanOrEqualTo(90.0));
        expect(city.lng, greaterThanOrEqualTo(-180.0));
        expect(city.lng, lessThanOrEqualTo(180.0));
      }
    });

    test('all cities have non-empty English and Arabic names', () {
      for (final city in prayerCities) {
        expect(city.en, isNotEmpty);
        expect(city.ar, isNotEmpty);
      }
    });

    test('all cities have a PrayerMethod', () {
      for (final city in prayerCities) {
        expect(city.method, isA<PrayerMethod>());
      }
    });

    test('contains expected major cities', () {
      final names = prayerCities.map((c) => c.en).toSet();
      expect(
        names,
        containsAll([
          'Makkah',
          'Madinah',
          'Riyadh',
          'Jeddah',
          'Cairo',
          'Alexandria',
          'Istanbul',
          'Ankara',
          'Dubai',
          'Abu Dhabi',
          'London',
          'Paris',
          'New York',
          'Jakarta',
          'Kuala Lumpur',
        ]),
      );
    });

    test('ids are unique', () {
      final ids = prayerCities.map((c) => c.id).toList();
      expect(ids.toSet().length, ids.length);
    });
  });

  group('prayerCityById', () {
    test('returns city for valid id', () {
      final city = prayerCityById('Makkah');
      expect(city, isNotNull);
      expect(city!.en, 'Makkah');
      expect(city.ar, 'مكة المكرمة');
      expect(city.method, PrayerMethod.ummAlQura);
    });

    test('returns city for another valid id', () {
      final city = prayerCityById('London');
      expect(city, isNotNull);
      expect(city!.en, 'London');
      expect(city.method, PrayerMethod.mwl);
    });

    test('returns null for unknown id', () {
      expect(prayerCityById('UnknownCity'), isNull);
    });

    test('returns null for null id', () {
      expect(prayerCityById(null), isNull);
    });

    test('returns null for empty string id', () {
      expect(prayerCityById(''), isNull);
    });

    test('case sensitive matching', () {
      expect(prayerCityById('makkah'), isNull);
      expect(prayerCityById('MAKKAH'), isNull);
      expect(prayerCityById('Makkah'), isNotNull);
    });
  });

  group('PrayerCity coordinate boundaries', () {
    test('handles extreme latitudes', () {
      const north = PrayerCity('North', 'شمال', 90.0, 0.0, PrayerMethod.mwl);
      const south = PrayerCity('South', 'جنوب', -90.0, 0.0, PrayerMethod.mwl);
      expect(north.lat, 90.0);
      expect(south.lat, -90.0);
    });

    test('handles extreme longitudes', () {
      const east = PrayerCity('East', 'شرق', 0.0, 180.0, PrayerMethod.mwl);
      const west = PrayerCity('West', 'غرب', 0.0, -180.0, PrayerMethod.mwl);
      expect(east.lng, 180.0);
      expect(west.lng, -180.0);
    });

    test('handles prime meridian and equator', () {
      const city = PrayerCity('Zero', 'صفر', 0.0, 0.0, PrayerMethod.mwl);
      expect(city.lat, 0.0);
      expect(city.lng, 0.0);
    });
  });
}
