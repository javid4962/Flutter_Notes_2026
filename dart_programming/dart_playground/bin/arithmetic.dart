import 'package:dart_playground/arithmetic.dart';

void main() {
  print(10 / 3);
  print(10 ~/ 3);
  print(10 % 3);
  print(-10 ~/ 3);
  print(-10 % 3);
  print((-10).remainder(3));
  final teams = splitUnits(23, 5);
  print('${teams.full} teams, ${teams.left} waiting');
  print(formatDuration(3725));
  print('${containersNeeded(41, 20)} pages');
  print('${containersNeeded(24, 6)} cartons');
}
