# Flutter Localization & Internationalization

## Topics :

```txt id="dr8ztw"
intl package
ARB files
flutter gen-l10n
AppLocalizations
Locale switching
RTL support
Date formatting
Number formatting
Currency formatting
Common mistakes
Best practices
Practice tasks
```

---

# 1. Introduction

When an app supports multiple languages and regions, we use two important concepts:

```txt id="es3529"
Internationalization → Preparing app for many languages/regions
Localization         → Providing actual translated content
```

Short forms:

```txt id="7m5nb5"
Internationalization → i18n
Localization         → l10n
```

Examples:

```txt id="oa2mkx"
English → Hello
Hindi   → नमस्ते
Telugu  → నమస్కారం
Arabic  → مرحباً
```

Localization is not only text translation. It also includes:

```txt id="c1uuhr"
Date format
Time format
Number format
Currency format
Text direction
Plural words
Region-specific content
```

Flutter’s official internationalization guide says Flutter provides only US English localizations by default; to support other languages, apps must add `flutter_localizations` and configure localization delegates and supported locales. ([Flutter][1])

---

# 2. Required Packages

For Flutter localization, commonly use:

```yaml id="sqkbpp"
dependencies:
  flutter:
    sdk: flutter

  flutter_localizations:
    sdk: flutter

  intl: any
```

Official Flutter docs recommend adding `flutter_localizations` from the Flutter SDK and adding `intl:any` so the app uses the version pinned by `flutter_localizations`. ([Flutter][1])

Commands:

```bash id="eumw5i"
flutter pub add flutter_localizations --sdk=flutter
flutter pub add intl:any
```

---

# 3. What is the `intl` Package?

## Simple Definition

`intl` is a Dart package used for internationalization and localization support.

Simple meaning:

```txt id="c3qiio"
intl = package for translated messages, date formatting, number formatting, currency formatting, and bidirectional text
```

The `intl` package provides internationalization/localization facilities including message translation, plurals, date and number formatting/parsing, and bidirectional text support. It defines important classes such as `Intl`, `DateFormat`, `NumberFormat`, and `BidiFormatter`. ([Dart packages][2])

---

## Common `intl` Classes

| Class           | Use                                               |
| --------------- | ------------------------------------------------- |
| `Intl`          | Locale control and internationalization utilities |
| `DateFormat`    | Format dates and times                            |
| `NumberFormat`  | Format numbers, currency, percentages             |
| `BidiFormatter` | Bidirectional text support                        |

---

# 4. Project Setup for `gen-l10n`

Flutter has a built-in localization generation tool called `gen-l10n`.

It reads `.arb` files and generates Dart localization classes.

## Step 1: Enable generation in `pubspec.yaml`

```yaml id="g2jfe9"
flutter:
  generate: true
```

Flutter docs say to enable the `generate` flag in the `flutter` section of `pubspec.yaml` before using Flutter’s localization generation flow. ([Flutter][1])

---

## Step 2: Create `l10n.yaml`

Create this file at the project root:

```txt id="jxb1u0"
project/
├── lib/
├── pubspec.yaml
└── l10n.yaml
```

Example:

```yaml id="gp1v21"
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
```

Meaning:

| Option                     | Meaning                               |
| -------------------------- | ------------------------------------- |
| `arb-dir`                  | Folder where `.arb` files are stored  |
| `template-arb-file`        | Main/default language ARB file        |
| `output-localization-file` | Generated Dart localization file name |

Flutter docs use this same `l10n.yaml` structure and explain that `.arb` files provide localization resources for the app. ([Flutter][1])

---

# 5. Recommended Folder Structure

```txt id="k9rk72"
lib/
├── l10n/
│   ├── app_en.arb
│   ├── app_hi.arb
│   ├── app_te.arb
│   └── app_ar.arb
├── main.dart
└── screens/
```

Example locales:

| File         | Language |
| ------------ | -------- |
| `app_en.arb` | English  |
| `app_hi.arb` | Hindi    |
| `app_te.arb` | Telugu   |
| `app_ar.arb` | Arabic   |

---

# 6. What are ARB Files?

## Simple Definition

ARB means **Application Resource Bundle**.

Simple meaning:

```txt id="ii8zr1"
ARB file = JSON-like translation file
```

Example:

```json id="mx7aze"
{
  "appTitle": "Food App",
  "welcomeMessage": "Welcome",
  "login": "Login"
}
```

ARB files are not normal Dart files. They are translation resource files.

Flutter’s localization tool reads these files and generates Dart getters/methods.

---

# 7. English ARB File

Create:

```txt id="kxuewq"
lib/l10n/app_en.arb
```

```json id="823c9p"
{
  "appTitle": "Food App",
  "@appTitle": {
    "description": "The title of the application"
  },

  "welcomeMessage": "Welcome",
  "@welcomeMessage": {
    "description": "Welcome text on the home screen"
  },

  "login": "Login",
  "@login": {
    "description": "Login button text"
  },

  "logout": "Logout",
  "@logout": {
    "description": "Logout button text"
  }
}
```

Explanation:

```txt id="tmwtuj"
"appTitle"     → translation key
"Food App"     → translated text
"@appTitle"    → metadata for translators
"description"  → tells translator where/why text is used
```

Flutter docs show the same pattern: the key becomes the generated getter name, and the value becomes the localized message. ([Flutter][1])

---

# 8. Hindi ARB File

Create:

```txt id="77soke"
lib/l10n/app_hi.arb
```

```json id="sgt0l3"
{
  "appTitle": "फूड ऐप",
  "welcomeMessage": "स्वागत है",
  "login": "लॉगिन",
  "logout": "लॉगआउट"
}
```

---

# 9. Telugu ARB File

Create:

```txt id="gcm54c"
lib/l10n/app_te.arb
```

```json id="rs3cwa"
{
  "appTitle": "ఫుడ్ యాప్",
  "welcomeMessage": "స్వాగతం",
  "login": "లాగిన్",
  "logout": "లాగౌట్"
}
```

---

# 10. Arabic ARB File

Create:

```txt id="h9dp4c"
lib/l10n/app_ar.arb
```

```json id="yqbgjc"
{
  "appTitle": "تطبيق الطعام",
  "welcomeMessage": "مرحباً",
  "login": "تسجيل الدخول",
  "logout": "تسجيل الخروج"
}
```

Arabic is a right-to-left language, so this file is useful for testing RTL support.

---

# 11. Generate Localization Files

Run:

```bash id="9vaw2v"
flutter gen-l10n
```

or simply:

```bash id="eyexyq"
flutter pub get
flutter run
```

Flutter docs say localization code generation runs automatically with `flutter pub get` or `flutter run`, and you can also manually run `flutter gen-l10n`. ([Flutter][1])

---

# 12. Import Generated Localizations

Depending on your output setup, your import commonly looks like:

```dart id="y5m36m"
import 'l10n/app_localizations.dart';
```

If your project uses a different output directory, import from that generated location.

---

# 13. Configure `MaterialApp`

```dart id="z6hx14"
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      home: const HomeScreen(),
    );
  }
}
```

Flutter docs show that `AppLocalizations` provides auto-generated `localizationsDelegates` and `supportedLocales`, so you can use them instead of manually listing delegates and locales. ([Flutter][1])

---

# 14. Manual Delegate Setup

You may also see this style:

```dart id="znkq6p"
MaterialApp(
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [
    Locale('en'),
    Locale('hi'),
    Locale('te'),
    Locale('ar'),
  ],
  home: const HomeScreen(),
)
```

Meaning:

| Delegate                                | Use                                         |
| --------------------------------------- | ------------------------------------------- |
| `AppLocalizations.delegate`             | Your app translations                       |
| `GlobalMaterialLocalizations.delegate`  | Material widget translations                |
| `GlobalWidgetsLocalizations.delegate`   | Basic widget direction/localization support |
| `GlobalCupertinoLocalizations.delegate` | Cupertino widget translations               |

---

# 15. Using Localized Text in UI

```dart id="m7accr"
Text(AppLocalizations.of(context)!.welcomeMessage)
```

Example:

```dart id="zdnc3t"
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
      ),
      body: Center(
        child: Text(l10n.welcomeMessage),
      ),
    );
  }
}
```

Important:

```txt id="ff7l4n"
Do not hardcode user-visible text.
Use AppLocalizations instead.
```

Bad:

```dart id="sq7pjl"
Text('Welcome')
```

Better:

```dart id="4g5twb"
Text(AppLocalizations.of(context)!.welcomeMessage)
```

---

# 16. Messages with Parameters

Sometimes translated text needs dynamic values.

Example:

```txt id="1413k4"
Hello Javid
Hello Rahul
Hello Anusha
```

In `app_en.arb`:

```json id="qslskh"
{
  "helloUser": "Hello {userName}",
  "@helloUser": {
    "description": "Greeting message with user's name",
    "placeholders": {
      "userName": {
        "type": "String",
        "example": "Javid"
      }
    }
  }
}
```

In `app_hi.arb`:

```json id="szas75"
{
  "helloUser": "नमस्ते {userName}"
}
```

Use in Dart:

```dart id="sn11ez"
Text(AppLocalizations.of(context)!.helloUser('Javid'))
```

Flutter docs explain that placeholders inside `{}` become positional parameters in the generated `AppLocalizations` method. ([Flutter][1])

---

# 17. Plural Messages

Plural messages change based on count.

Example:

```txt id="yi2rln"
0 items
1 item
5 items
```

In `app_en.arb`:

```json id="c2c2hf"
{
  "cartItems": "{count, plural, =0{No items} =1{1 item} other{{count} items}}",
  "@cartItems": {
    "description": "Shows number of items in cart",
    "placeholders": {
      "count": {
        "type": "int",
        "example": "3"
      }
    }
  }
}
```

Use:

```dart id="otzxv6"
Text(AppLocalizations.of(context)!.cartItems(3))
```

Output:

```txt id="18x42b"
3 items
```

The `intl` docs describe plural support through `Intl.plural`, and Flutter’s localization guide includes placeholders, plurals, and selects as part of ARB localization. ([Dart packages][3])

---

# 18. Select Messages

Use select when text changes based on a category.

Example:

```txt id="1joby5"
Male/Female/Other
Admin/User/Guest
Online/Offline
```

ARB:

```json id="xu28c2"
{
  "userRole": "{role, select, admin{Admin dashboard} doctor{Doctor dashboard} patient{Patient dashboard} other{User dashboard}}",
  "@userRole": {
    "description": "Dashboard title based on user role",
    "placeholders": {
      "role": {
        "type": "String",
        "example": "doctor"
      }
    }
  }
}
```

Use:

```dart id="s7cpes"
Text(AppLocalizations.of(context)!.userRole('doctor'))
```

Output:

```txt id="hgmjzt"
Doctor dashboard
```

---

# 19. Locale Switching

## What is Locale Switching?

Locale switching means changing the app language while the app is running.

Example:

```txt id="bl5lur"
English → Hindi
Hindi → Telugu
Telugu → Arabic
```

---

## Step 1: Store Selected Locale in State

```dart id="87r49h"
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? selectedLocale;

  void changeLocale(Locale locale) {
    setState(() {
      selectedLocale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LocaleProvider(
      selectedLocale: selectedLocale,
      changeLocale: changeLocale,
      child: MaterialApp(
        locale: selectedLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
  }
}
```

---

# 20. Simple Locale Provider Using `InheritedWidget`

```dart id="51226l"
class LocaleProvider extends InheritedWidget {
  const LocaleProvider({
    super.key,
    required this.selectedLocale,
    required this.changeLocale,
    required super.child,
  });

  final Locale? selectedLocale;
  final void Function(Locale locale) changeLocale;

  static LocaleProvider of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<LocaleProvider>();

    assert(provider != null, 'LocaleProvider not found');

    return provider!;
  }

  @override
  bool updateShouldNotify(LocaleProvider oldWidget) {
    return selectedLocale != oldWidget.selectedLocale;
  }
}
```

---

# 21. Language Selection Screen

```dart id="3h5wa1"
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = LocaleProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Language'),
      ),
      body: ListView(
        children: [
          RadioListTile<Locale>(
            title: const Text('English'),
            value: const Locale('en'),
            groupValue: provider.selectedLocale,
            onChanged: (locale) {
              if (locale != null) {
                provider.changeLocale(locale);
              }
            },
          ),
          RadioListTile<Locale>(
            title: const Text('हिन्दी'),
            value: const Locale('hi'),
            groupValue: provider.selectedLocale,
            onChanged: (locale) {
              if (locale != null) {
                provider.changeLocale(locale);
              }
            },
          ),
          RadioListTile<Locale>(
            title: const Text('తెలుగు'),
            value: const Locale('te'),
            groupValue: provider.selectedLocale,
            onChanged: (locale) {
              if (locale != null) {
                provider.changeLocale(locale);
              }
            },
          ),
          RadioListTile<Locale>(
            title: const Text('العربية'),
            value: const Locale('ar'),
            groupValue: provider.selectedLocale,
            onChanged: (locale) {
              if (locale != null) {
                provider.changeLocale(locale);
              }
            },
          ),
        ],
      ),
    );
  }
}
```

---

# 22. Persisting Locale with `shared_preferences`

For production apps, store selected locale so the app remembers the language after restart.

Add package:

```bash id="f615w4"
flutter pub add shared_preferences
```

Save:

```dart id="95vr48"
Future<void> saveLocale(Locale locale) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('languageCode', locale.languageCode);
}
```

Load:

```dart id="812aum"
Future<Locale?> loadLocale() async {
  final prefs = await SharedPreferences.getInstance();
  final code = prefs.getString('languageCode');

  if (code == null) return null;

  return Locale(code);
}
```

Use it inside your app state.

---

# 23. Complete Locale Switching Example

```dart id="nh4y4g"
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';

void main() {
  runApp(const LocalizationDemoApp());
}

class LocalizationDemoApp extends StatefulWidget {
  const LocalizationDemoApp({super.key});

  @override
  State<LocalizationDemoApp> createState() => _LocalizationDemoAppState();
}

class _LocalizationDemoAppState extends State<LocalizationDemoApp> {
  Locale? selectedLocale;

  void changeLocale(Locale locale) {
    setState(() {
      selectedLocale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LocaleProvider(
      selectedLocale: selectedLocale,
      changeLocale: changeLocale,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: selectedLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
  }
}

class LocaleProvider extends InheritedWidget {
  const LocaleProvider({
    super.key,
    required this.selectedLocale,
    required this.changeLocale,
    required super.child,
  });

  final Locale? selectedLocale;
  final void Function(Locale locale) changeLocale;

  static LocaleProvider of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<LocaleProvider>();

    assert(provider != null, 'LocaleProvider not found');

    return provider!;
  }

  @override
  bool updateShouldNotify(LocaleProvider oldWidget) {
    return selectedLocale != oldWidget.selectedLocale;
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: 'Language',
            icon: const Icon(Icons.language),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LanguageScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Text(
          l10n.welcomeMessage,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    );
  }
}

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = LocaleProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Language'),
      ),
      body: ListView(
        children: [
          RadioListTile<Locale>(
            title: const Text('English'),
            value: const Locale('en'),
            groupValue: provider.selectedLocale,
            onChanged: (locale) {
              if (locale != null) provider.changeLocale(locale);
            },
          ),
          RadioListTile<Locale>(
            title: const Text('हिन्दी'),
            value: const Locale('hi'),
            groupValue: provider.selectedLocale,
            onChanged: (locale) {
              if (locale != null) provider.changeLocale(locale);
            },
          ),
          RadioListTile<Locale>(
            title: const Text('తెలుగు'),
            value: const Locale('te'),
            groupValue: provider.selectedLocale,
            onChanged: (locale) {
              if (locale != null) provider.changeLocale(locale);
            },
          ),
          RadioListTile<Locale>(
            title: const Text('العربية'),
            value: const Locale('ar'),
            groupValue: provider.selectedLocale,
            onChanged: (locale) {
              if (locale != null) provider.changeLocale(locale);
            },
          ),
        ],
      ),
    );
  }
}
```

---

# 24. RTL Support

## What is RTL?

RTL means **Right-to-Left**.

Some languages are written from right to left.

Examples:

```txt id="v9uxyj"
Arabic
Hebrew
Persian
Urdu
```

When RTL language is selected, UI should adapt:

```txt id="1k51vn"
Text aligns right
Rows may flip direction
Back arrow direction changes
Navigation layout adjusts
Start/end padding changes
```

Flutter’s internationalization docs say that after adding `flutter_localizations`, Material and Cupertino widgets should be localized and widgets should adapt to localized messages, including correct left-to-right or right-to-left layout. ([Flutter][1])

---

# 25. Use Directional Properties

For RTL support, avoid fixed left/right when the meaning is “start/end”.

## Avoid

```dart id="uubt32"
EdgeInsets.only(left: 16, right: 8)
```

## Prefer

```dart id="m12l26"
EdgeInsetsDirectional.only(start: 16, end: 8)
```

---

## Common Directional Classes

| Non-directional                       | Directional                               |
| ------------------------------------- | ----------------------------------------- |
| `EdgeInsets.only(left/right)`         | `EdgeInsetsDirectional.only(start/end)`   |
| `Alignment.centerLeft`                | `AlignmentDirectional.centerStart`        |
| `BorderRadius.only(topLeft/topRight)` | Use carefully with direction-aware design |
| `Positioned(left/right)`              | `PositionedDirectional(start/end)`        |

---

# 26. RTL-Friendly Example

```dart id="pndgvp"
Container(
  padding: const EdgeInsetsDirectional.only(
    start: 16,
    end: 12,
    top: 10,
    bottom: 10,
  ),
  alignment: AlignmentDirectional.centerStart,
  child: const Text('Localized text'),
)
```

Meaning:

```txt id="0ztyji"
In English: start = left
In Arabic:  start = right
```

---

# 27. Checking Current Text Direction

```dart id="3j2nff"
final direction = Directionality.of(context);

if (direction == TextDirection.rtl) {
  debugPrint('RTL layout');
} else {
  debugPrint('LTR layout');
}
```

---

# 28. Forcing Directionality for Testing

```dart id="rngydx"
Directionality(
  textDirection: TextDirection.rtl,
  child: YourWidget(),
)
```

Use this only for testing or special cases.

In normal localization, let Flutter set the direction based on locale.

---

# 29. RTL Icon Awareness

Some icons should mirror in RTL.

Examples:

```txt id="ykrlww"
Back arrow
Forward arrow
Navigation arrow
Next/previous icons
```

Use Material icons that already support direction where possible, or use `Transform` carefully for custom icons.

Example:

```dart id="x3bqnz"
Icon(Icons.arrow_back)
```

Usually adapts correctly in Material navigation contexts.

For custom SVG/icons, test in Arabic or Hebrew.

---

# 30. Date Formatting with `intl`

## Why Format Dates?

Different countries write dates differently.

Example:

```txt id="9oj4hl"
US English → 6/14/2026
British English → 14/06/2026
Hindi/India style → 14 जून 2026
Arabic → ١٤‏/٦‏/٢٠٢٦
```

`DateFormat` formats and parses dates in a locale-sensitive way. It supports standard date/time formats and custom patterns; date elements such as month names, weekday names, and field order can vary across locales. ([Dart packages][4])

---

## Import

```dart id="fy3fe5"
import 'package:intl/intl.dart';
```

---

## Basic Date Formatting

```dart id="umh2g2"
final DateTime now = DateTime.now();

final String formattedDate = DateFormat.yMMMd().format(now);

debugPrint(formattedDate);
```

Example output:

```txt id="r93tmv"
Jun 14, 2026
```

---

## Date Formatting with Locale

```dart id="4o9ymu"
final DateTime now = DateTime.now();

final String english = DateFormat.yMMMd('en').format(now);
final String hindi = DateFormat.yMMMd('hi').format(now);
final String telugu = DateFormat.yMMMd('te').format(now);
final String arabic = DateFormat.yMMMd('ar').format(now);

debugPrint(english);
debugPrint(hindi);
debugPrint(telugu);
debugPrint(arabic);
```

---

## Time Formatting

```dart id="zihphb"
final String time = DateFormat.jm().format(DateTime.now());

debugPrint(time);
```

Example:

```txt id="fxq6mi"
3:45 PM
```

---

## Date + Time Formatting

```dart id="jaj1md"
final String dateTime = DateFormat.yMMMd().add_jm().format(DateTime.now());

debugPrint(dateTime);
```

Example:

```txt id="k1usqw"
Jun 14, 2026 3:45 PM
```

---

## Custom Date Pattern

```dart id="tyyx1o"
final String customDate = DateFormat('dd-MM-yyyy').format(DateTime.now());

debugPrint(customDate);
```

Output:

```txt id="j36z7y"
14-06-2026
```

Use custom patterns carefully because they may not feel natural in every locale.

Prefer locale-aware constructors where possible:

```dart id="vxrsrd"
DateFormat.yMMMd()
DateFormat.yMd()
DateFormat.jm()
DateFormat.EEEE()
```

---

# 31. Date Formatting Initialization Note

For default `en_US`, date formatting does not require initialization. For other locales, `intl` date formatting data may need initialization using `initializeDateFormatting`. The `DateFormat` docs show importing `package:intl/date_symbol_data_local.dart` and calling `initializeDateFormatting('fr_FR', null)` before using that locale’s date data. ([Dart packages][4])

Example:

```dart id="6y125r"
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('hi_IN');

  runApp(const MyApp());
}
```

In many Flutter apps using `flutter_localizations`, common app localization flow handles many practical cases, but when you directly format dates with `intl` for specific locales, know this initialization rule.

---

# 32. Number Formatting with `intl`

Different regions write numbers differently.

Example:

```txt id="if2ulw"
English → 1,234,567.89
German  → 1.234.567,89
Hindi/India grouping → 12,34,567.89
```

Flutter’s localization generation tool uses `NumberFormat` from the `intl` package for locale-based number and currency formatting. ([Flutter][1])

---

## Basic Number Format

```dart id="7l40vg"
final number = 1234567;

final formatted = NumberFormat.decimalPattern().format(number);

debugPrint(formatted);
```

Output:

```txt id="alxx9r"
1,234,567
```

---

## Number Format with Locale

```dart id="r7lfgz"
final number = 1234567.89;

final english = NumberFormat.decimalPattern('en_US').format(number);
final indian = NumberFormat.decimalPattern('en_IN').format(number);
final arabic = NumberFormat.decimalPattern('ar').format(number);

debugPrint(english);
debugPrint(indian);
debugPrint(arabic);
```

Example idea:

```txt id="gpaxqv"
en_US → 1,234,567.89
en_IN → 12,34,567.89
```

---

# 33. Currency Formatting

```dart id="w0y30c"
final price = 1299.50;

final rupees = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
).format(price);

debugPrint(rupees);
```

Output:

```txt id="spg4v8"
₹1,299.50
```

---

## Currency Without Decimal Digits

```dart id="2kr4gl"
final price = 1299;

final rupees = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
).format(price);

debugPrint(rupees);
```

Output:

```txt id="ytuk0x"
₹1,299
```

---

## Percentage Formatting

```dart id="6faqk5"
final discount = 0.25;

final formattedDiscount = NumberFormat.percentPattern().format(discount);

debugPrint(formattedDiscount);
```

Output:

```txt id="i7lsoi"
25%
```

---

# 34. Formatting Using Current App Locale

You can read the current locale from Flutter:

```dart id="eact09"
final Locale locale = Localizations.localeOf(context);
final String localeName = locale.toLanguageTag();
```

Use with `intl`:

```dart id="mdw5l7"
final formattedDate = DateFormat.yMMMd(localeName).format(DateTime.now());

final formattedPrice = NumberFormat.currency(
  locale: localeName,
  symbol: '₹',
).format(1299);
```

Complete example:

```dart id="0c0hz4"
class FormatExample extends StatelessWidget {
  const FormatExample({super.key});

  @override
  Widget build(BuildContext context) {
    final localeName = Localizations.localeOf(context).toLanguageTag();

    final today = DateFormat.yMMMd(localeName).format(DateTime.now());

    final price = NumberFormat.currency(
      locale: localeName,
      symbol: '₹',
      decimalDigits: 0,
    ).format(1299);

    return Column(
      children: [
        Text(today),
        Text(price),
      ],
    );
  }
}
```

---

# 35. Date and Number Formatting Inside ARB

Flutter `gen-l10n` can format date and number placeholders from ARB metadata.

Example ARB date:

```json id="22th97"
{
  "orderDate": "Order date: {date}",
  "@orderDate": {
    "description": "Shows order date",
    "placeholders": {
      "date": {
        "type": "DateTime",
        "format": "yMMMd"
      }
    }
  }
}
```

Use:

```dart id="g9lrb2"
Text(AppLocalizations.of(context)!.orderDate(DateTime.now()))
```

Flutter’s docs explain that `DateTime` placeholder values are formatted with `DateFormat` from the `intl` package, and number/currency placeholders use `NumberFormat`. ([Flutter][1])

---

## Currency Placeholder Example

```json id="y8w8v5"
{
  "productPrice": "Price: {price}",
  "@productPrice": {
    "description": "Shows product price",
    "placeholders": {
      "price": {
        "type": "double",
        "format": "currency",
        "optionalParameters": {
          "symbol": "₹",
          "decimalDigits": 0
        }
      }
    }
  }
}
```

Use:

```dart id="ifcc8y"
Text(AppLocalizations.of(context)!.productPrice(1299))
```

---

# 36. Complete Example ARB Files

## `app_en.arb`

```json id="g6sdlu"
{
  "appTitle": "Food App",
  "@appTitle": {
    "description": "Application title"
  },

  "welcomeMessage": "Welcome to Food App",
  "@welcomeMessage": {
    "description": "Home screen welcome message"
  },

  "helloUser": "Hello {userName}",
  "@helloUser": {
    "description": "Greeting with user name",
    "placeholders": {
      "userName": {
        "type": "String",
        "example": "Javid"
      }
    }
  },

  "cartItems": "{count, plural, =0{No items in cart} =1{1 item in cart} other{{count} items in cart}}",
  "@cartItems": {
    "description": "Number of cart items",
    "placeholders": {
      "count": {
        "type": "int",
        "example": "3"
      }
    }
  },

  "orderDate": "Order date: {date}",
  "@orderDate": {
    "description": "Order date message",
    "placeholders": {
      "date": {
        "type": "DateTime",
        "format": "yMMMd"
      }
    }
  },

  "productPrice": "Price: {price}",
  "@productPrice": {
    "description": "Product price message",
    "placeholders": {
      "price": {
        "type": "double",
        "format": "currency",
        "optionalParameters": {
          "symbol": "₹",
          "decimalDigits": 0
        }
      }
    }
  }
}
```

---

## `app_hi.arb`

```json id="lc5kj6"
{
  "appTitle": "फूड ऐप",
  "welcomeMessage": "फूड ऐप में आपका स्वागत है",
  "helloUser": "नमस्ते {userName}",
  "cartItems": "{count, plural, =0{कार्ट में कोई आइटम नहीं है} =1{कार्ट में 1 आइटम है} other{कार्ट में {count} आइटम हैं}}",
  "orderDate": "ऑर्डर की तारीख: {date}",
  "productPrice": "कीमत: {price}"
}
```

---

# 37. Common Beginner Mistakes

## Mistake 1: Forgetting `flutter.generate`

Wrong:

```yaml id="r88nzm"
flutter:
  assets:
    - assets/images/
```

Correct:

```yaml id="cft5zz"
flutter:
  generate: true
  assets:
    - assets/images/
```

---

## Mistake 2: Wrong ARB File Name

If `l10n.yaml` says:

```yaml id="o3ekap"
template-arb-file: app_en.arb
```

Then this file must exist:

```txt id="n6kr3h"
lib/l10n/app_en.arb
```

Wrong:

```txt id="34jcw3"
english.arb
en_app.arb
app_english.arb
```

---

## Mistake 3: Missing Key in Another Language

English:

```json id="sh2azf"
{
  "login": "Login",
  "logout": "Logout"
}
```

Hindi:

```json id="5a8sw3"
{
  "login": "लॉगिन"
}
```

Problem:

```txt id="0i7qwe"
logout key is missing in Hindi file.
```

Keep keys consistent across all ARB files.

---

## Mistake 4: Hardcoding Text

Bad:

```dart id="6tpw79"
Text('Login')
```

Better:

```dart id="58bltz"
Text(AppLocalizations.of(context)!.login)
```

---

## Mistake 5: Using Left/Right Instead of Start/End

Bad for RTL:

```dart id="524z3q"
padding: EdgeInsets.only(left: 16)
```

Better:

```dart id="k3n6nm"
padding: EdgeInsetsDirectional.only(start: 16)
```

---

## Mistake 6: Formatting Dates Manually

Bad:

```dart id="ir2v7a"
'${date.day}/${date.month}/${date.year}'
```

Better:

```dart id="5j2y5l"
DateFormat.yMMMd(localeName).format(date)
```

Manual formatting does not adapt well to locale.

---

## Mistake 7: Using Same Currency Symbol for Every Locale

Bad:

```dart id="shecs8"
'₹$price'
```

Better:

```dart id="26wxot"
NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
).format(price)
```

---

# 38. Best Practices

```txt id="r6ctva"
Use Flutter built-in gen-l10n for standard localization.
Keep ARB files inside lib/l10n.
Use clear key names like loginButton, cartItems, orderDate.
Add descriptions in the template ARB file.
Use placeholders for dynamic values.
Use plural syntax for counts.
Use select syntax for categories.
Use AppLocalizations.of(context)! for translated text.
Use MaterialApp.locale for manual locale switching.
Persist selected language using shared_preferences.
Use EdgeInsetsDirectional and AlignmentDirectional for RTL support.
Test Arabic or Hebrew to verify RTL layout.
Use DateFormat for dates.
Use NumberFormat for numbers, currency, and percentages.
Avoid hardcoded user-facing text.
```

---

# 39. Practice Tasks

## Task 1: Basic Localization Setup

Create localization files:

```txt id="ly7bhg"
app_en.arb
app_hi.arb
app_te.arb
```

Add translations for:

```txt id="g38c7h"
appTitle
welcomeMessage
login
logout
profile
settings
```

---

## Task 2: Use AppLocalizations

Create a home screen that displays:

```txt id="ejmim4"
App title in AppBar
Welcome message in body
Login button
Logout button
```

Use only `AppLocalizations`.

---

## Task 3: Locale Switcher

Create language selection using:

```txt id="dx83ix"
RadioListTile
Locale('en')
Locale('hi')
Locale('te')
Locale('ar')
```

Change app language without restarting.

---

## Task 4: RTL Testing

Add Arabic ARB file.

Test:

```txt id="6ryrjb"
Text direction
AppBar alignment
Padding start/end
Back button direction
ListTile layout
```

Replace left/right layout values with directional values.

---

## Task 5: Date Formatting

Show current date in:

```txt id="ywks7e"
English
Hindi
Telugu
Arabic
```

Use:

```dart id="x6u87d"
DateFormat.yMMMd(localeName)
```

---

## Task 6: Number and Currency Formatting

Format:

```txt id="pdzi7z"
1234567.89
1299.50
0.25 as percentage
```

Use:

```txt id="sjtto4"
NumberFormat.decimalPattern
NumberFormat.currency
NumberFormat.percentPattern
```

---

# 40. Quick Revision

```txt id="8tj6i2"
intl
Package for i18n/l10n, date formatting, number formatting, plurals, and bidi text.

ARB file
JSON-like translation resource file.

flutter gen-l10n
Flutter tool that generates localization Dart code from ARB files.

AppLocalizations
Generated class used to access translated text.

Locale switching
Changing MaterialApp.locale at runtime.

RTL support
Right-to-left layout support for languages like Arabic and Hebrew.

DateFormat
Formats dates/times based on locale.

NumberFormat
Formats numbers, currency, percentages based on locale.
```

---

# 41. Final Summary

Use this decision guide:

```txt id="02snp8"
Need translated app text?
Use ARB files + flutter gen-l10n.

Need generated Dart getters?
Use AppLocalizations.

Need dynamic user values in translations?
Use placeholders.

Need item counts?
Use plural messages.

Need role/category text?
Use select messages.

Need runtime language change?
Change MaterialApp.locale.

Need Arabic/Hebrew support?
Use RTL-friendly directional layout.

Need local date format?
Use DateFormat.

Need local number/currency format?
Use NumberFormat.
```

Most professional Flutter apps use this structure:

```txt id="1t09z4"
lib/l10n/
├── app_en.arb
├── app_hi.arb
├── app_te.arb
└── app_ar.arb

l10n.yaml
pubspec.yaml
main.dart
```

Most important rule:

```txt id="rslse5"
Do not hardcode user-facing text, dates, numbers, or currency.
Use localization and formatting tools so the app feels native in every language and region.
```

[1]: https://docs.flutter.dev/ui/internationalization "Internationalizing Flutter apps"
[2]: https://pub.dev/packages/intl "intl | Dart package"
[3]: https://pub.dev/documentation/intl/latest/ "intl - Dart API docs"
[4]: https://pub.dev/documentation/intl/latest/intl/DateFormat-class.html "DateFormat class - intl library - Dart API"
