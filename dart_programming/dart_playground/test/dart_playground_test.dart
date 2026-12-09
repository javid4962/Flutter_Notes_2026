import 'package:dart_playground/dart_playground.dart';
import 'package:test/test.dart';

void main() {
  group('Modules 01-03: Fundamentals, Control Flow & Closures', () {
    test('fizzBuzz evaluates pattern switches accurately', () {
      expect(fizzBuzz(3), 'Fizz');
      expect(fizzBuzz(5), 'Buzz');
      expect(fizzBuzz(15), 'FizzBuzz');
      expect(fizzBuzz(7), '7');
    });

    test('makeCounter keeps independent closure state per instance', () {
      final a = makeCounter(start: 5);
      final b = makeCounter();
      expect(a(), 6);
      expect(a(), 7);
      expect(b(), 1);
    });

    test('shippingTier handles VIP guard and numeric thresholds', () {
      expect(shippingTier(200, isVip: true), 'Free VIP Express');
      expect(shippingTier(1200, isVip: false), 'Free Standard');
      expect(shippingTier(500, isVip: false), 'Standard Paid');
    });
  });

  group('Modules 04-06: OOP, Collections & Dart 3 Features', () {
    test('UserId extension type validates usr_ prefix', () {
      expect(const UserId('usr_42').isValid, isTrue);
      expect(const UserId('42').isValid, isFalse);
    });

    test('Stack pushes, pops, peeks, and throws on empty pop', () {
      final stack = Stack<int>()..push(10)..push(20);
      expect(stack.peek, 20);
      expect(stack.pop(), 20);
      expect(stack.pop(), 10);
      expect(stack.isEmpty, isTrue);
      expect(() => stack.pop(), throwsStateError);
    });

    test('isBalancedBrackets validates nested pairs', () {
      expect(isBalancedBrackets('({[]})'), isTrue);
      expect(isBalancedBrackets('([)]'), isFalse);
      expect(isBalancedBrackets('((('), isFalse);
    });

    test('minMax returns Record bounds and guards empty input', () {
      final (low, high) = minMax([40, 3, 99, 12]);
      expect(low, 3);
      expect(high, 99);
      expect(() => minMax([]), throwsArgumentError);
    });

    test('countWords tallies normalized case-insensitive counts', () {
      expect(countWords('Dart is great and dart is fast'), {
        'dart': 2,
        'is': 2,
        'great': 1,
        'and': 1,
        'fast': 1,
      });
    });
  });

  group('Modules 07-09: Errors, Async Streams & Isolates', () {
    test('decodeJsonObject returns Ok on valid map and Err on malformed JSON', () {
      final ok = decodeJsonObject('{"course":"Dart","modules":12}');
      expect(ok, isA<Ok<Map<String, Object?>>>());
      expect((ok as Ok<Map<String, Object?>>).value['modules'], 12);

      final bad = decodeJsonObject('{invalid');
      expect(bad, isA<Err<Map<String, Object?>>>());
    });

    test('countdownStream emits ordered integers and closes', () async {
      await expectLater(
        countdownStream(3, step: const Duration(milliseconds: 1)),
        emitsInOrder([3, 2, 1, 0, emitsDone]),
      );
    });

    test('countPrimesInIsolate computes primes off main Isolate', () async {
      final count = await countPrimesInIsolate(100);
      expect(count, 25);
    });
  });

  group('Module 12: SOLID TaskService & Repository Streams', () {
    late InMemoryTaskRepository repo;
    late TaskService service;

    setUp(() {
      repo = InMemoryTaskRepository();
      service = TaskService(repo);
    });

    tearDown(() async {
      await repo.dispose();
    });

    test('rejects blank title and adds valid immutable tasks', () {
      expect(service.addTask('   '), isA<Err<TaskItem>>());

      final created = service.addTask('Master Isolates');
      expect(created, isA<Ok<TaskItem>>());
      expect(repo.getAll().length, 1);
      expect(repo.getAll().first.done, isFalse);
    });

    test('toggleDone updates completion state and emits on watchAll stream', () async {
      final events = <int>[];
      final sub = repo.watchAll().listen((list) => events.add(list.where((t) => t.done).length));

      service.addTask('Task A');
      final toggled = service.toggleDone('tsk_1');
      await Future<void>.delayed(Duration.zero);

      expect(toggled, isA<Ok<TaskItem>>());
      expect((toggled as Ok<TaskItem>).value.done, isTrue);
      expect(events, [0, 1]);
      expect(service.toggleDone('missing'), isA<Err<TaskItem>>());

      await sub.cancel();
    });
  });
}
