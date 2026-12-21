# Dart 02–12 · execution log

Dart 3.14.0 on Windows. Original line numbers refer to 848760e. Each extracted entry point ran separately with the playground package resolution. Stack locations are omitted. Clock readings and timer callbacks describe one run only.

62 exact matches, two variable transcripts and 12 runs without a standard Output block. The 12 include three test programs. The logger did not execute fragments or shell commands.

## D02 L62 · Match

```text
Low battery — turn on saver mode!
```

## D02 L83 · Match

```text
Grade A
Needs Practice
```

## D02 L112 · Match

```text
3 unread messages
```

## D02 L132 · Match

```text
Valid Quadrant-1 point: x=12, y=25
Rejected input: (-3, 10)
```

## D02 L161 · Match

```text
Playback running...
Playback paused.
```

## D02 L190 · Match

```text
Success (201)
Client Error (404)
Server Error (503)
```

## D02 L234 · Match

```text
Step i=1 -> total=1
Step i=2 -> total=3
Step i=3 -> total=6
Step i=4 -> total=10
```

## D02 L264 · Match

```text
Mastering: Dart
Mastering: OOP
Mastering: Streams
```

## D02 L287 · Match

```text
do-while runs attempt #1 even if condition ends false!
```

## D02 L319 · Match

```text
Number: 1
Number: 3
```

## D02 L337 · Match

```text
Found 20 at row=0, col=1 -> exiting BOTH loops!
```

## D02 L365 · Match

```text
ORD-1: Confirmed -> ₹60 Standard
ORD-2: Skipped (unpaid)
ORD-3: Confirmed -> Free Priority Express
```

## D02 L415 · Run only

```text
1
2
Fizz
4
Buzz
Fizz
7
8
Fizz
Buzz
11
Fizz
13
14
FizzBuzz
Free (VIP)
```

## D03 L43 · Match

```text
Sum = 20
```

## D03 L72 · Match

```text
36
```

## D03 L113 · Match

```text
Diya (Student)
Javid (Mentor - Batch 2026)
```

## D03 L139 · Match

```text
#dart
@dart
```

## D03 L167 · Match

```text
After flat ₹50: 450.0
After 10% off: 450.0
```

## D03 L193 · Match

```text
-> Functions
-> Closures
```

## D03 L238 · Match

```text
A1: 11
A2: 12
B1: 1
A3: 13
```

## D03 L278 · Match

```text
Evens: [10, 22, 40]
Big >= 25: [33, 40]
```

## D03 L309 · Match

```text
4! = 24
```

## D03 L359 · Run only

```text
24
[4, 7, 2]
```

## D04 L36 · Match

```text
Hi, I am Aarav and I scored 88.
Hi, I am Diya and I scored 96.
```

## D04 L75 · Match

```text
t1=1, t2=2, next=3
```

## D04 L103 · Match

```text
Room temp: 24.5°C
```

## D04 L127 · Match

```text
Unit: 1.0
Square(5): 25.0
```

## D04 L162 · Match

```text
Same memory instance? true
```

## D04 L187 · Match

```text
Meera -> Member
```

## D04 L223 · Match

```text
Current balance: ₹500.0
```

## D04 L256 · Match

```text
Coin area = 28.27
Card area = 20.00
```

## D04 L319 · Match

```text
File
```

## D04 L361 · Match

```text
Equal values? true
Set deduped count: 1
```

## D04 L411 · Run only

```text
Javid earns 4.5%
Shop business checking (0%)
Unique ISBN count: 1
```

## D05 L45 · Match

```text
growable : [Dart, Flutter, AI]
fixed    : [0, 0, 0]
squares  : [1, 4, 9, 16]
readOnly : [Dart, Flutter]
```

## D05 L73 · Match

```text
items  : [A, B, C, D, E]
middle : [B, C, D]
```

## D05 L98 · Match

```text
All devs     : {Javid, Aarav, Diya, Meera}
Both teams   : {Javid, Diya}
Android only : {Aarav}
```

## D05 L120 · Match

```text
Aarav scored 85
Diya scored 92
Javid scored 85
```

## D05 L160 · Match

```text
checking 1
  checking 2
  checking 3
  checking 4
Final result: [20, 40]
```

## D05 L197 · Match

```text
Numbers: [10, 25, 15] | Sum: 50
Flattened: [Dart, Flutter, AI]
```

## D05 L226 · Match

```text
[Dashboard, Admin Settings, Module 1, Module 2, Help]
[Dashboard, Module 1, Module 2]
```

## D05 L258 · Match

```text
Top: /courses | Popped: /courses | Now top: /home
```

## D05 L304 · Run only

```text
{dart: 2, is: 2, neat: 1, and: 1, fast: 1}
Positive sum: 35
```

## D06 L53 · Match

```text
safeLength(null)  = 0
safeLength("hi")  = 2
bioLength         = 8
```

## D06 L96 · Match

```text
100
3.5
200: Loaded
```

## D06 L133 · Match

```text
GET -> idempotent/safe? true
POST -> idempotent/safe? false
DELETE -> idempotent/safe? false
```

## D06 L166 · Match

```text
Flutter & dart
```

## D06 L190 · Match

```text
User usr_101 cancelled ord_999
```

## D06 L222 · Match

```text
Min=3, Max=92
Equal records? true
```

## D06 L252 · Match

```text
Order #42 (first: Book)
Invalid non-positive ID: -1
Malformed payload
```

## D06 L278 · Match

```text
Home: (lat: 16.5, lng: 80.6) | Vector: Vector2D(8.0, 12.0)
```

## D06 L324 · Run only

```text
Valid email? true
first=10, middle=[20, 30, 40], last=50
10 USD in INR: ₹840.0
```

## D07 L51 · Match

```text
Please enter digits only (received "twenty-five").
Program kept running safely!
```

## D07 L75 · Match

```text
1. Opening config reader...
2. Closing config reader (ALWAYS runs!).
Bad number text: Invalid radix-10 number
```

## D07 L118 · Variable stack frames

```text
[Log] Saw error inside wrapper
Caller sees origin:
#0      step3DeepFailure (file:...)
#1      step2Wrapper (file:...)
```

## D07 L159 · Match

```text
Notify user -> Need ₹250.0 more.
```

## D07 L215 · Match

```text
Answer: 5.0
Error handled cleanly: Division by zero is not allowed
```

## D07 L273 · Run only

```text
Success: {status: 200}
Failed: Malformed JSON: Unexpected character
```

## D08 L54 · Match

```text
A. Sync start
B. Sync end
C. Microtask Queue
D. Event Queue (regular Future)
```

## D08 L96 · Match

```text
Loading greeting...
Welcome, Javid!
```

## D08 L130 · Variable timing

```text
Aarav has 4 alerts (finished in ~126ms)
```

## D08 L166 · Match

```text
Callback resolved cleanly!
```

## D08 L207 · Match

```text
Countdown: 3
Countdown: 2
Countdown: 1
Liftoff!
```

## D08 L235 · Match

```text
Listener got: HELLO
Listener got: DART STREAMS
Stream closed!
```

## D08 L285 · Run only

```text
Diya -> score=98, badges=5
Tick: 10
Tick: 30
Tick: 50
Tick: 70
```

## D09 L64 · Run only

```text
Main Isolate responsive tick #7
Main Isolate responsive tick #10
Worker Isolate finished! Primes <= 20,000 = 2262
```

## D09 L113 · Match

```text
DART ISOLATES
ZERO LOCKS
```

## D09 L223 · Run only

```text
Decoded item count in worker Isolate: 5000
```

## D10 L67 · Match

```text
Mine: (3.0, 4.0) | Math magnitude: 5.0
```

## D11 L47 · Run only

```text
+3: All tests passed!
```

## D11 L114 · Run only

```text
+1: All tests passed!
```

## D11 L233 · Run only

```text
+2: All tests passed!
```

## D12 L95 · Match

```text
Flat ₹100 off ₹500 -> ₹400.0
20% off ₹500       -> ₹400.0
```

## D12 L153 · Match

```text
[NOTIFY] Order ORD-77 confirmed!
```

## D12 L198 · Match

```text
By length: [AI, Dart, Flutter]
A-Z      : [AI, Dart, Flutter]
```

## D12 L221 · Match

```text
[Log] Writing "theme" = "dark"
[Log] Reading "theme"
Value: dark
```
