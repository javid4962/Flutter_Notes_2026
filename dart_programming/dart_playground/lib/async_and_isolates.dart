import 'dart:convert';
import 'dart:isolate';

/// Exhaustive sealed Result type modeling recoverable outcomes (Module 07).
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  final T value;
  const Ok(this.value);
}

final class Err<T> extends Result<T> {
  final String message;
  const Err(this.message);
}

/// Safely decodes a JSON object without leaking untyped dynamic exceptions.
Result<Map<String, Object?>> decodeJsonObject(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, Object?>) return Ok(decoded);
    return const Err('Expected top-level JSON object');
  } on FormatException catch (e) {
    return Err('Malformed JSON: ${e.message}');
  }
}

/// Streams a sequence of countdown integers asynchronously (Module 08).
Stream<int> countdownStream(
  int from, {
  Duration step = const Duration(milliseconds: 5),
}) async* {
  for (var i = from; i >= 0; i--) {
    await Future<void>.delayed(step);
    yield i;
  }
}

/// Counts primes up to [limit] on a worker Isolate (Module 09).
Future<int> countPrimesInIsolate(int limit) {
  return Isolate.run(() {
    var count = 0;
    for (var n = 2; n <= limit; n++) {
      var prime = true;
      for (var d = 2; d * d <= n; d++) {
        if (n % d == 0) {
          prime = false;
          break;
        }
      }
      if (prime) count++;
    }
    return count;
  });
}
