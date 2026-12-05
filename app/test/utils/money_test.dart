import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/utils/money.dart';

void main() {
  group('splitEvenly', () {
    test('divides an even amount equally', () {
      expect(splitEvenly(900000, 3), [300000, 300000, 300000]);
    });

    test('gives leftover kuruş to the first shares', () {
      expect(splitEvenly(10000, 3), [3334, 3333, 3333]);
      expect(splitEvenly(10001, 4), [2501, 2500, 2500, 2500]);
    });

    test('shares always add up to the total', () {
      for (final count in [1, 2, 3, 4, 5, 6, 7]) {
        final shares = splitEvenly(123457, count);
        expect(shares.length, count);
        expect(shares.reduce((a, b) => a + b), 123457);
      }
    });

    test('rejects zero members', () {
      expect(() => splitEvenly(1000, 0), throwsArgumentError);
    });
  });

  group('splitBill', () {
    test('splits evenly when no amounts are given', () {
      expect(splitBill(10000, 3), [3334, 3333, 3333]);
    });

    test('keeps custom amounts that add up to the total', () {
      expect(splitBill(1000000, 2, customKurus: [600000, 400000]), [
        600000,
        400000,
      ]);
    });

    test('rejects custom amounts that do not add up to the total', () {
      expect(
        () => splitBill(1000000, 2, customKurus: [600000, 300000]),
        throwsArgumentError,
      );
      expect(
        () => splitBill(1000000, 2, customKurus: [600000, 500000]),
        throwsArgumentError,
      );
    });

    test('rejects a missing, zero or negative amount', () {
      expect(
        () => splitBill(1000000, 3, customKurus: [600000, 400000]),
        throwsArgumentError,
      );
      expect(
        () => splitBill(1000000, 2, customKurus: [1000000, 0]),
        throwsArgumentError,
      );
      expect(
        () => splitBill(1000000, 2, customKurus: [1100000, -100000]),
        throwsArgumentError,
      );
    });
  });
}
