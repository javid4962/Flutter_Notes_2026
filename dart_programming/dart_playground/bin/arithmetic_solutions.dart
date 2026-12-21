import 'package:dart_playground/arithmetic.dart';

List<int> distribute(int amount, int people) {
  final share = splitUnits(amount, people);
  return List.generate(people, (i) => share.full + (i < share.left ? 1 : 0));
}

({int cartons, int spare}) dispatch(int units, int size) {
  final cartons = containersNeeded(units, size);
  return (cartons: cartons, spare: cartons * size - units);
}

void main() {
  print(splitUnits(17, 4));
  const n = 482;
  print([n ~/ 100, (n ~/ 10) % 10, n % 10]);
  print(splitUnits(135, 60));
  print([-17 ~/ 5, -17 % 5, (-17).remainder(5)]);
  print([0, 59, 60].map(formatDuration).toList());
  print([0, 1, 20, 21].map((n) => containersNeeded(n, 20)).toList());
  print(distribute(100, 3));
  var checked = 0;
  for (var n = 0; n <= 150; n++) {
    for (var size = 1; size <= 20; size++) {
      final count = containersNeeded(n, size);
      if (count * size < n || (count - 1) * size >= n) {
        throw StateError('Incorrect packing for $n at $size');
      }
      checked++;
    }
  }
  print('$checked cases');
  try {
    containersNeeded(20, 0);
  } on ArgumentError {
    print('Invalid capacity rejected');
  }
  print(dispatch(24, 6));
  print(dispatch(25, 6));
}
