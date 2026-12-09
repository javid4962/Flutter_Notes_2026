import 'package:dart_playground/dart_playground.dart';

Future<void> main() async {
  print('=== Dart Programming Playground (Modules 01–12) ===');

  // Modules 01–03: Control flow & closures
  final counter = makeCounter(start: 10);
  print('FizzBuzz(15): ${fizzBuzz(15)} | Counter: ${counter()}, ${counter()}');
  print('Shipping: ${shippingTier(850, isVip: true)}');

  // Modules 04–06: Extension types, Records, Collections
  const uid = UserId('usr_javid');
  print('UserId valid? ${uid.isValid}');
  final (low, high) = minMax([12, 4, 99, 27]);
  print('minMax: low=$low, high=$high');
  print('Balanced brackets? ${isBalancedBrackets("({[]})")}');
  print('Word freq: ${countWords("Dart is fast and Dart scales")}');

  // Modules 07–09: Result, Streams & Isolates
  final primes = await countPrimesInIsolate(1000);
  print('Primes <= 1000 (computed in Isolate): $primes');

  // Module 12: SOLID Task Engine
  final repo = InMemoryTaskRepository();
  final service = TaskService(repo);
  service.addTask('Study Dart 3 Patterns');
  service.addTask('Run dart test');
  service.toggleDone('tsk_1');
  print('Tasks: ${service.listSorted()}');
  await repo.dispose();
}
