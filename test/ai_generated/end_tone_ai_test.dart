import 'package:flutter_test/flutter_test.dart';
import 'package:future_os/features/focus/domain/end_tone.dart';

void main() {
  group('EndTone', () {
    group('resource getter', () {
      test('returns null for system', () {
        expect(EndTone.system.resource, isNull);
      });

      test('returns correct resource name for gentle', () {
        expect(EndTone.gentle.resource, equals('alarm_gentle'));
      });

      test('returns correct resource name for beeps', () {
        expect(EndTone.beeps.resource, equals('alarm_beeps'));
      });

      test('returns correct resource name for wood', () {
        expect(EndTone.wood.resource, equals('alarm_wood'));
      });

      test('returns correct resource name for bird', () {
        expect(EndTone.bird.resource, equals('alarm_bird'));
      });

      test('returns correct resource name for stream', () {
        expect(EndTone.stream.resource, equals('alarm_stream'));
      });
    });

    group('byName static method', () {
      test('returns correct enum for valid name "gentle"', () {
        expect(EndTone.byName('gentle'), equals(EndTone.gentle));
      });

      test('returns correct enum for valid name "beeps"', () {
        expect(EndTone.byName('beeps'), equals(EndTone.beeps));
      });

      test('returns correct enum for valid name "wood"', () {
        expect(EndTone.byName('wood'), equals(EndTone.wood));
      });

      test('returns correct enum for valid name "bird"', () {
        expect(EndTone.byName('bird'), equals(EndTone.bird));
      });

      test('returns correct enum for valid name "stream"', () {
        expect(EndTone.byName('stream'), equals(EndTone.stream));
      });

      test('returns correct enum for valid name "system"', () {
        expect(EndTone.byName('system'), equals(EndTone.system));
      });

      test('returns gentle for invalid name', () {
        expect(EndTone.byName('invalid'), equals(EndTone.gentle));
      });

      test('returns gentle for empty string', () {
        expect(EndTone.byName(''), equals(EndTone.gentle));
      });

      test('returns gentle for null', () {
        expect(EndTone.byName(null), equals(EndTone.gentle));
      });

      test('is case sensitive', () {
        expect(EndTone.byName('Gentle'), equals(EndTone.gentle));
        expect(EndTone.byName('BEEPS'), equals(EndTone.gentle));
        expect(EndTone.byName('System'), equals(EndTone.gentle));
      });
    });

    group('enum values', () {
      test('has exactly 6 values', () {
        expect(EndTone.values.length, equals(6));
      });

      test('values are in expected order', () {
        expect(
          EndTone.values,
          equals([
            EndTone.gentle,
            EndTone.beeps,
            EndTone.wood,
            EndTone.bird,
            EndTone.stream,
            EndTone.system,
          ]),
        );
      });

      test('each value has unique name', () {
        final names = EndTone.values.map((e) => e.name).toSet();
        expect(names.length, equals(6));
      });
    });
  });
}
