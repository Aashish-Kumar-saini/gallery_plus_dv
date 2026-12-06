import 'package:flutter_test/flutter_test.dart';
import 'package:gallery_hunter_plus/core/constants/color_filters.dart';
import 'package:gallery_hunter_plus/core/utils/date_grouping.dart';
import 'package:gallery_hunter_plus/core/utils/pin_hasher.dart';

void main() {
  group('PinHasher', () {
    test('hashes and verifies matching PIN with salt', () {
      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hashPin('2580', salt);

      expect(
        PinHasher.verifyPin(
          inputPin: '2580',
          storedHash: hash,
          storedSalt: salt,
        ),
        isTrue,
      );
      expect(
        PinHasher.verifyPin(
          inputPin: '1234',
          storedHash: hash,
          storedSalt: salt,
        ),
        isFalse,
      );
    });
  });

  group('DateGrouping', () {
    test('formats Today, Yesterday, and Month Year headers', () {
      final now = DateTime(2026, 12, 6, 15, 30);

      expect(
        DateGrouping.formatTimelineHeader(
          DateTime(2026, 12, 6, 8, 0),
          now: now,
        ),
        equals('Today'),
      );
      expect(
        DateGrouping.formatTimelineHeader(
          DateTime(2026, 12, 5, 22, 10),
          now: now,
        ),
        equals('Yesterday'),
      );
      expect(
        DateGrouping.formatTimelineHeader(
          DateTime(2026, 10, 14, 12, 0),
          now: now,
        ),
        equals('October 2026'),
      );
    });
  });

  group('ColorFilterPresets', () {
    test('composeMatrix preserves identity when brightness=0 and contrast=1', () {
      final result = ColorFilterPresets.composeMatrix(
        baseMatrix: ColorFilterPresets.original.matrix,
        brightness: 0.0,
        contrast: 1.0,
      );
      expect(result, equals(ColorFilterPresets.original.matrix));
    });
  });
}
