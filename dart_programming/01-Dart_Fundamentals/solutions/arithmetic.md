# Division workshop answers

Run `dart run bin/arithmetic_solutions.dart` from the Dart playground. Follow the [solution code](../../dart_playground/bin/arithmetic_solutions.dart) alongside the [shared functions](../../dart_playground/lib/arithmetic.dart).

1. **Pencils.** Split 17 by 4. Giving four to each uses 16, leaving one. A fifth each would require 20.
2. **Digits.** Divide by 100 to remove two trailing digits. Divide by 10 and take modulo 10 to isolate the middle digit. Modulo 10 alone retains the units. This yields [4, 8, 2] for a three-digit positive input.
3. **Minutes.** Each full group contains 60. Two groups consume 120 and leave 15.
4. **Signed values.** The truncated quotient is −3, modulo is 3 and remainder is −2. Multiplying −3 by 5 and adding −2 reconstructs −17.
5. **Timer.** Splitting the remaining seconds by 60 gives 0m 0s, 0m 59s and 1m 0s, each with zero hours. The remainder cannot reach the capacity.
6. **Pages.** Empty input needs zero pages. A first item opens one. Twenty fills that page. The next item opens a second. Output [0, 1, 1, 2].
7. **Paise.** Allocate 33 each and give the one remaining paise to the first recipient, producing [34, 33, 33]. A recurring payment may need to rotate the first recipient for fairness.
8. **Minimality.** The two loops check 151 × 20 = 3,020 cases. Test both sufficient capacity and insufficient capacity with one fewer. Testing only the first property would allow arbitrarily many empty cartons.
9. **Off by one.** Use the shared helper. It validates capacity first, then adds one only for a positive remainder. The results are 0, 1 and 2. Zero capacity throws ArgumentError.
10. **Dispatch.** Subtract units from total available slots. Four cartons hold 24 exactly. Five hold 25 with five spare. A negative count fails in splitUnits before reaching the multiplication.

[Back to the lesson](../lessons/09-arithmetic-division-and-modulo.md)
