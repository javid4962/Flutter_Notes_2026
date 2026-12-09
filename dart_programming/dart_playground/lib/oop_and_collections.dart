/// Zero-allocation extension type wrapping validated user IDs (Module 06).
extension type const UserId(String raw) {
  bool get isValid => raw.startsWith('usr_') && raw.length > 4;
}

/// Generic LIFO Stack data structure (Module 05).
class Stack<T> {
  final List<T> _storage = [];

  void push(T item) => _storage.add(item);

  T pop() {
    if (_storage.isEmpty) {
      throw StateError('Cannot pop from empty Stack');
    }
    return _storage.removeLast();
  }

  T? get peek => _storage.isEmpty ? null : _storage.last;
  bool get isEmpty => _storage.isEmpty;
  int get length => _storage.length;
}

/// Balances brackets cleanly using [Stack] (Modules 05 & 11).
bool isBalancedBrackets(String input) {
  const pairs = {')': '(', ']': '[', '}': '{'};
  final stack = Stack<String>();
  for (final ch in input.split('')) {
    if (pairs.containsValue(ch)) {
      stack.push(ch);
    } else if (pairs.containsKey(ch)) {
      if (stack.isEmpty || stack.pop() != pairs[ch]) return false;
    }
  }
  return stack.isEmpty;
}

/// Returns `(min, max)` using a Dart 3 Record.
(int min, int max) minMax(List<int> nums) {
  if (nums.isEmpty) {
    throw ArgumentError('List must not be empty');
  }
  var low = nums.first;
  var high = nums.first;
  for (final n in nums) {
    if (n < low) low = n;
    if (n > high) high = n;
  }
  return (low, high);
}

/// Counts word frequencies using `Map.update` (Module 05).
Map<String, int> countWords(String sentence) {
  final counts = <String, int>{};
  for (final word in sentence.toLowerCase().split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    counts.update(word, (n) => n + 1, ifAbsent: () => 1);
  }
  return counts;
}
