/// Pure Dart playground modules matching Curriculum Stages 01–03.
String fizzBuzz(int n) => switch ((n % 3 == 0, n % 5 == 0)) {
      (true, true) => 'FizzBuzz',
      (true, false) => 'Fizz',
      (false, true) => 'Buzz',
      (false, false) => '$n',
    };

/// Returns a stateful counter closure encapsulating an initial count.
int Function() makeCounter({int start = 0}) {
  var count = start;
  return () {
    count++;
    return count;
  };
}

/// Evaluates shipping tier using Dart 3 switch expressions & `when` guards.
String shippingTier(int orderTotal, {required bool isVip}) =>
    switch (orderTotal) {
      _ when isVip => 'Free VIP Express',
      >= 1000 => 'Free Standard',
      _ => 'Standard Paid',
    };
