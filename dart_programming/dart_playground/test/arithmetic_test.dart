import 'package:dart_playground/arithmetic.dart';
import 'package:test/test.dart';

void main() {
  test('negative quotients truncate toward zero', () {
    expect(-10 ~/ 3, -3);
    expect(-10 % 3, 2);
    expect((-10).remainder(3), -1);
    expect(10 ~/ -3, -3);
    expect(10 % -3, 1);
    expect(10 / 2, isA<double>());
  });

  test('reject invalid inputs before dividing', () {
    expect(() => splitUnits(-1, 5), throwsArgumentError);
    expect(() => containersNeeded(0, 0), throwsArgumentError);
    expect(() => containersNeeded(2, -1), throwsArgumentError);
    expect(() => formatDuration(-1), throwsArgumentError);
  });

  test('duration boundaries', () {
    const cases = {
      0: '0h 0m 0s',
      59: '0h 0m 59s',
      60: '0h 1m 0s',
      3599: '0h 59m 59s',
      3600: '1h 0m 0s',
      3725: '1h 2m 5s',
    };
    cases.forEach((seconds, text) => expect(formatDuration(seconds), text));
  });

  test('minimal number of containers across exact and partial groups', () {
    for (var count = 0; count <= 150; count++) {
      for (var capacity = 1; capacity <= 20; capacity++) {
        final parts = splitUnits(count, capacity);
        expect(parts.full * capacity + parts.left, count);
        expect(parts.left, inInclusiveRange(0, capacity - 1));
        final n = containersNeeded(count, capacity);
        expect(n * capacity, greaterThanOrEqualTo(count));
        expect((n - 1) * capacity, lessThan(count));
      }
    }
  });
}
