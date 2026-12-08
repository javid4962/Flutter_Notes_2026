# Flutter Advanced Input Handling

## Topics Covered

```txt
Date & time pickers
file_picker
image_picker
input formatters
keyboard types
focus handling
```

---

# 1. Introduction

Flutter apps often need input beyond normal text fields.

Examples:

```txt
Select date of birth
Select appointment time
Upload resume/PDF
Pick profile image
Allow only numbers in phone field
Show email keyboard
Move focus from one TextField to another
Hide keyboard after submit
```

Flutter provides built-in date/time picker functions, input formatter APIs, keyboard configuration, and focus management tools. For file and image selection, commonly used packages include `file_picker` and `image_picker`.

---

# 2. Date Picker

## What is Date Picker?

A date picker allows the user to select a date from a calendar dialog.

Simple meaning:

```txt
Date picker = calendar popup for selecting date
```

Flutter’s `showDatePicker()` shows a Material Design date picker dialog and returns a `Future<DateTime?>`. If the user selects a date, it returns that date; if the user cancels, it returns `null`. ([Flutter API Docs][1])

---

## Basic Date Picker Example

```dart
DateTime? selectedDate;

Future<void> pickDate(BuildContext context) async {
  final DateTime? pickedDate = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
  );

  if (pickedDate != null) {
    setState(() {
      selectedDate = pickedDate;
    });
  }
}
```

---

## Usage with Button

```dart
ElevatedButton(
  onPressed: () {
    pickDate(context);
  },
  child: const Text('Select Date'),
)
```

---

## Display Selected Date

```dart
Text(
  selectedDate == null
      ? 'No date selected'
      : 'Selected date: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
)
```

---

## Important Properties

| Property      | Meaning                     |
| ------------- | --------------------------- |
| `context`     | Current widget context      |
| `initialDate` | Date shown first            |
| `firstDate`   | Earliest selectable date    |
| `lastDate`    | Latest selectable date      |
| `helpText`    | Text shown at top of picker |
| `cancelText`  | Cancel button text          |
| `confirmText` | Confirm button text         |

---

## Date of Birth Example

```dart
Future<void> pickDateOfBirth(BuildContext context) async {
  final DateTime today = DateTime.now();

  final DateTime? dob = await showDatePicker(
    context: context,
    initialDate: DateTime(today.year - 18),
    firstDate: DateTime(1950),
    lastDate: today,
    helpText: 'Select Date of Birth',
  );

  if (dob != null) {
    setState(() {
      selectedDate = dob;
    });
  }
}
```

Use this for:

```txt
Date of birth
Appointment date
Booking date
Delivery date
Event date
```

### `showDateRangePicker` & `selectableDayPredicate`

Use `showDateRangePicker` for hotel/trip bookings, and `selectableDayPredicate` to disable unavailable dates (such as weekends):

```dart
// 1. Date Range Picker
final DateTimeRange? range = await showDateRangePicker(
  context: context,
  firstDate: DateTime.now(),
  lastDate: DateTime(2030),
  helpText: 'Select Check-in & Check-out',
);

// 2. Disable Sundays in showDatePicker
final DateTime? weekdayOnly = await showDatePicker(
  context: context,
  initialDate: DateTime.now(),
  firstDate: DateTime(2024),
  lastDate: DateTime(2030),
  selectableDayPredicate: (day) => day.weekday != DateTime.sunday,
);
```

---

# 3. Time Picker

## What is Time Picker?

A time picker allows the user to select time.

Simple meaning:

```txt
Time picker = clock popup for selecting time
```

Flutter’s `showTimePicker()` displays a Material time picker dialog and returns a `Future<TimeOfDay?>`. If the user confirms the time, the selected time is returned; if canceled, it returns `null`.

---

## Basic Time Picker Example

```dart
TimeOfDay? selectedTime;

Future<void> pickTime(BuildContext context) async {
  final TimeOfDay? pickedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.now(),
  );

  if (pickedTime != null) {
    setState(() {
      selectedTime = pickedTime;
    });
  }
}
```

---

## Display Selected Time

```dart
Text(
  selectedTime == null
      ? 'No time selected'
      : 'Selected time: ${selectedTime!.format(context)}',
)
```

Use `selectedTime!.format(context)` because it formats time based on locale and device settings.

---

## Time Picker Use Cases

```txt
Appointment time
Consultation slot time
Alarm time
Delivery time
Reminder time
Class timing
```

---

# 4. Date + Time Picker Combined Example

```dart
class DateTimePickerScreen extends StatefulWidget {
  const DateTimePickerScreen({super.key});

  @override
  State<DateTimePickerScreen> createState() => _DateTimePickerScreenState();
}

class _DateTimePickerScreenState extends State<DateTimePickerScreen> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  Future<void> pickDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  String get dateText {
    if (selectedDate == null) return 'No date selected';

    return '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}';
  }

  String get timeText {
    if (selectedTime == null) return 'No time selected';

    return selectedTime!.format(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Date & Time Picker'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date'),
              subtitle: Text(dateText),
              trailing: ElevatedButton(
                onPressed: pickDate,
                child: const Text('Pick'),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Time'),
              subtitle: Text(timeText),
              trailing: ElevatedButton(
                onPressed: pickTime,
                child: const Text('Pick'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

# 5. `file_picker`

## What is `file_picker`?

`file_picker` is a package used to pick files from the device file manager.

Simple meaning:

```txt
file_picker = open native file explorer and select files
```

The package description says it allows using the native file explorer to pick single or multiple files, with extension filtering support. ([Dart packages][2])

---

## Add Dependency

In `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter

  file_picker: ^latest
```

Then run:

```bash
flutter pub get
```

Use the latest version shown on pub.dev for your project.

---

## Pick Single File

```dart
import 'package:file_picker/file_picker.dart';

Future<void> pickSingleFile() async {
  final FilePickerResult? result = await FilePicker.platform.pickFiles();

  if (result != null) {
    final PlatformFile file = result.files.first;

    debugPrint('File name: ${file.name}');
    debugPrint('File size: ${file.size}');
    debugPrint('File path: ${file.path}');
  } else {
    debugPrint('User cancelled file picking');
  }
}
```

---

## Pick Specific File Types

```dart
Future<void> pickPdfFile() async {
  final FilePickerResult? result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['pdf'],
  );

  if (result != null) {
    final file = result.files.first;
    debugPrint('Selected PDF: ${file.name}');
  }
}
```

---

## Pick Multiple Files

```dart
Future<void> pickMultipleFiles() async {
  final FilePickerResult? result = await FilePicker.platform.pickFiles(
    allowMultiple: true,
  );

  if (result != null) {
    for (final file in result.files) {
      debugPrint('File: ${file.name}');
    }
  }
}
```

---

## Common Use Cases

```txt
Upload resume
Upload PDF document
Upload prescription
Upload ID proof
Upload medical report
Upload invoice
Select Excel/CSV file
```

---

# 6. `image_picker`

## What is `image_picker`?

`image_picker` is a Flutter plugin used to select images from the gallery or capture new pictures using the camera. The package page describes it as a plugin for picking images from the image library and taking new pictures with the camera. ([Dart packages][3])

Simple meaning:

```txt
image_picker = pick image from gallery or camera
```

---

## Add Dependency

In `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter

  image_picker: ^latest
```

Then run:

```bash
flutter pub get
```

Use the current version from pub.dev for your project.

---

## Pick Image from Gallery

```dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerScreen extends StatefulWidget {
  const ImagePickerScreen({super.key});

  @override
  State<ImagePickerScreen> createState() => _ImagePickerScreenState();
}

class _ImagePickerScreenState extends State<ImagePickerScreen> {
  final ImagePicker picker = ImagePicker();
  File? selectedImage;

  Future<void> pickImageFromGallery() async {
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        selectedImage == null
            ? const Text('No image selected')
            : Image.file(
                selectedImage!,
                width: 200,
                height: 200,
                fit: BoxFit.cover,
              ),
        ElevatedButton(
          onPressed: pickImageFromGallery,
          child: const Text('Pick from Gallery'),
        ),
      ],
    );
  }
}
```

---

## Pick Image from Camera

```dart
Future<void> pickImageFromCamera() async {
  final XFile? image = await picker.pickImage(
    source: ImageSource.camera,
  );

  if (image != null) {
    setState(() {
      selectedImage = File(image.path);
    });
  }
}
```

---

## Pick Image with Quality and Size

```dart
final XFile? image = await picker.pickImage(
  source: ImageSource.gallery,
  imageQuality: 70,
  maxWidth: 800,
  maxHeight: 800,
);
```

Use this to reduce image size before upload.

---

## Common Use Cases

```txt
Profile photo
Doctor profile image
Product image
Prescription image
ID proof image
Banner image
Chat image
```

---

# 7. `file_picker` vs `image_picker`

| Feature        | `file_picker`              | `image_picker`                       |
| -------------- | -------------------------- | ------------------------------------ |
| Main purpose   | Pick documents/files       | Pick or capture images/videos        |
| Opens          | Native file explorer       | Gallery/camera                       |
| Good for       | PDF, DOC, Excel, any file  | Profile image, camera image          |
| Multiple files | Supported                  | Supported for images in package APIs |
| File filtering | Strong extension filtering | Media-source focused                 |

Use this rule:

```txt
Need PDF/document/file? Use file_picker.
Need camera/gallery image? Use image_picker.
```

---

# 8. Input Formatters

## What are Input Formatters?

Input formatters control what the user can type into a text field.

Simple meaning:

```txt
Input formatter = filter or format text while typing
```

Flutter’s `TextInputFormatter` is used to create custom input formatting logic, and `FilteringTextInputFormatter` can allow or deny characters based on patterns. ([Flutter API Docs][4])

---

## Allow Only Numbers

```dart
import 'package:flutter/services.dart';

TextField(
  keyboardType: TextInputType.number,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
  ],
  decoration: const InputDecoration(
    labelText: 'Phone Number',
    border: OutlineInputBorder(),
  ),
)
```

This allows only digits.

---

## Limit Input Length

```dart
TextField(
  inputFormatters: [
    LengthLimitingTextInputFormatter(10),
  ],
  decoration: const InputDecoration(
    labelText: 'Mobile Number',
    border: OutlineInputBorder(),
  ),
)
```

---

## Allow Only Letters

```dart
TextField(
  inputFormatters: [
    FilteringTextInputFormatter.allow(
      RegExp(r'[a-zA-Z ]'),
    ),
  ],
  decoration: const InputDecoration(
    labelText: 'Name',
    border: OutlineInputBorder(),
  ),
)
```

---

## Deny Special Characters

```dart
TextField(
  inputFormatters: [
    FilteringTextInputFormatter.deny(
      RegExp(r'[!@#\$%^&*(),.?":{}|<>]'),
    ),
  ],
  decoration: const InputDecoration(
    labelText: 'Username',
    border: OutlineInputBorder(),
  ),
)
```

---

## Phone Number Field Example

```dart
TextFormField(
  keyboardType: TextInputType.phone,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(10),
  ],
  decoration: const InputDecoration(
    labelText: 'Phone Number',
    prefixIcon: Icon(Icons.phone),
    border: OutlineInputBorder(),
  ),
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    if (value.length != 10) {
      return 'Enter 10 digit phone number';
    }

    return null;
  },
)
```

---

## Custom `TextInputFormatter` (Example: Auto Uppercase)

You can extend `TextInputFormatter` to transform input in real time (e.g., PAN card, promo code, or vehicle plate):

```dart
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

// Usage:
TextField(
  inputFormatters: [UpperCaseTextFormatter()],
  decoration: const InputDecoration(labelText: 'Promo Code'),
)
```

---

# 9. Keyboard Types

## What is `keyboardType`?

`keyboardType` controls which keyboard appears for a text field.

Simple meaning:

```txt
keyboardType = choose correct keyboard layout
```

Flutter’s `TextField.keyboardType` property controls the type of keyboard used for editing text. It defaults to normal text for single-line fields and multiline keyboard for multiline fields. ([Flutter API Docs][5])

---

## Common Keyboard Types

| Keyboard Type                   | Use Case               |
| ------------------------------- | ---------------------- |
| `TextInputType.text`            | Normal text            |
| `TextInputType.name`            | Person name            |
| `TextInputType.emailAddress`    | Email input            |
| `TextInputType.phone`           | Phone number           |
| `TextInputType.number`          | Numeric input          |
| `TextInputType.url`             | Website URL            |
| `TextInputType.multiline`       | Multi-line text        |
| `TextInputType.datetime`        | Date/time input        |
| `TextInputType.visiblePassword` | Password visible input |

### Examples for Additional `TextInputType` & `TextInputAction` Values

```dart
// Decimal & signed numbers (e.g., price or temperature)
const TextField(
  keyboardType: TextInputType.numberWithOptions(decimal: true, signed: true),
  decoration: InputDecoration(labelText: 'Price (₹)'),
)

// URL keyboard with "Go" action
const TextField(
  keyboardType: TextInputType.url,
  textInputAction: TextInputAction.go,
  decoration: InputDecoration(labelText: 'Website'),
)

// Person name with auto-capitalized words + autofill
const TextField(
  keyboardType: TextInputType.name,
  textCapitalization: TextCapitalization.words,
  autofillHints: [AutofillHints.name],
  decoration: InputDecoration(labelText: 'Full Name'),
)
```

---

## Email Keyboard

```dart
TextField(
  keyboardType: TextInputType.emailAddress,
  decoration: const InputDecoration(
    labelText: 'Email',
    border: OutlineInputBorder(),
  ),
)
```

---

## Number Keyboard

```dart
TextField(
  keyboardType: TextInputType.number,
  decoration: const InputDecoration(
    labelText: 'Age',
    border: OutlineInputBorder(),
  ),
)
```

---

## Multi-line Keyboard

```dart
TextField(
  keyboardType: TextInputType.multiline,
  maxLines: 5,
  decoration: const InputDecoration(
    labelText: 'Address',
    border: OutlineInputBorder(),
  ),
)
```

---

## Keyboard Type + Formatter

Important:

```txt
keyboardType only changes keyboard layout.
inputFormatters actually restrict input.
```

Example:

```dart
TextField(
  keyboardType: TextInputType.number,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
  ],
)
```

This is better than using only `keyboardType`.

---

# 10. Focus Handling

## What is Focus?

Focus means which input field is currently active and receiving keyboard input.

Simple meaning:

```txt
Focus = active input field
```

Flutter’s focus documentation explains that `FocusNode` is commonly created when you need to call `requestFocus()` to control focus manually. ([Flutter][6])

---

## `FocusNode`

A `FocusNode` controls focus for a field.

```dart
final FocusNode emailFocusNode = FocusNode();
final FocusNode passwordFocusNode = FocusNode();
```

Use it in a field:

```dart
TextField(
  focusNode: emailFocusNode,
)
```

---

## Move Focus to Next Field

```dart
TextField(
  focusNode: emailFocusNode,
  textInputAction: TextInputAction.next,
  decoration: const InputDecoration(
    labelText: 'Email',
  ),
  onSubmitted: (_) {
    FocusScope.of(context).requestFocus(passwordFocusNode);
  },
)
```

Password field:

```dart
TextField(
  focusNode: passwordFocusNode,
  textInputAction: TextInputAction.done,
  decoration: const InputDecoration(
    labelText: 'Password',
  ),
)
```

---

## Hide Keyboard

```dart
FocusScope.of(context).unfocus();
```

Example:

```dart
ElevatedButton(
  onPressed: () {
    FocusScope.of(context).unfocus();
  },
  child: const Text('Hide Keyboard'),
)
```

---

## Tap Outside to Hide Keyboard

```dart
GestureDetector(
  onTap: () {
    FocusScope.of(context).unfocus();
  },
  child: Scaffold(
    appBar: AppBar(
      title: const Text('Focus Demo'),
    ),
    body: const FormWidget(),
  ),
)
```

---

## Dispose FocusNodes

```dart
@override
void dispose() {
  emailFocusNode.dispose();
  passwordFocusNode.dispose();
  super.dispose();
}
```

FocusNodes should be disposed when no longer needed.

---

# 11. Complete Focus Handling Example

```dart
class FocusDemoScreen extends StatefulWidget {
  const FocusDemoScreen({super.key});

  @override
  State<FocusDemoScreen> createState() => _FocusDemoScreenState();
}

class _FocusDemoScreenState extends State<FocusDemoScreen> {
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode passwordFocusNode = FocusNode();

  @override
  void dispose() {
    nameFocusNode.dispose();
    emailFocusNode.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  void submitForm() {
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Form submitted'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Focus Handling'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                focusNode: nameFocusNode,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) {
                  FocusScope.of(context).requestFocus(emailFocusNode);
                },
              ),

              const SizedBox(height: 16),

              TextField(
                focusNode: emailFocusNode,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) {
                  FocusScope.of(context).requestFocus(passwordFocusNode);
                },
              ),

              const SizedBox(height: 16),

              TextField(
                focusNode: passwordFocusNode,
                obscureText: true,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) {
                  submitForm();
                },
              ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: submitForm,
                child: const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

# 12. Complete Example: Registration Form with Date, File, Image, Formatter, Focus

```dart
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class AdvancedInputFormScreen extends StatefulWidget {
  const AdvancedInputFormScreen({super.key});

  @override
  State<AdvancedInputFormScreen> createState() =>
      _AdvancedInputFormScreenState();
}

class _AdvancedInputFormScreenState extends State<AdvancedInputFormScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  final FocusNode nameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();

  final ImagePicker imagePicker = ImagePicker();

  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  File? selectedImage;
  PlatformFile? selectedFile;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    nameFocusNode.dispose();
    phoneFocusNode.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  Future<void> pickResume() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result != null) {
      setState(() {
        selectedFile = result.files.first;
      });
    }
  }

  Future<void> pickProfileImage() async {
    final XFile? image = await imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  void submitForm() {
    FocusScope.of(context).unfocus();

    if (formKey.currentState!.validate()) {
      if (selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select date of birth')),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Form submitted successfully')),
      );

      debugPrint('Name: ${nameController.text}');
      debugPrint('Phone: ${phoneController.text}');
      debugPrint('DOB: $selectedDate');
      debugPrint('Time: ${selectedTime?.format(context)}');
      debugPrint('File: ${selectedFile?.name}');
      debugPrint('Image: ${selectedImage?.path}');
    }
  }

  String get dateText {
    if (selectedDate == null) return 'Select Date of Birth';

    return '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}';
  }

  String get timeText {
    if (selectedTime == null) return 'Select Preferred Time';

    return selectedTime!.format(context);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Advanced Input Form'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                GestureDetector(
                  onTap: pickProfileImage,
                  child: CircleAvatar(
                    radius: 45,
                    backgroundImage:
                        selectedImage == null ? null : FileImage(selectedImage!),
                    child: selectedImage == null
                        ? const Icon(Icons.camera_alt, size: 35)
                        : null,
                  ),
                ),

                const SizedBox(height: 20),

                TextFormField(
                  controller: nameController,
                  focusNode: nameFocusNode,
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.name,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[a-zA-Z ]'),
                    ),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  onFieldSubmitted: (_) {
                    FocusScope.of(context).requestFocus(phoneFocusNode);
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: phoneController,
                  focusNode: phoneFocusNode,
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Phone number is required';
                    }

                    if (value.length != 10) {
                      return 'Enter 10 digit phone number';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(dateText),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: pickDate,
                ),

                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: Text(timeText),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: pickTime,
                ),

                ListTile(
                  leading: const Icon(Icons.attach_file),
                  title: Text(
                    selectedFile == null
                        ? 'Upload Resume'
                        : selectedFile!.name,
                  ),
                  trailing: const Icon(Icons.upload_file),
                  onTap: pickResume,
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: submitForm,
                    child: const Text('Submit'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

---

# 13. Common Beginner Mistakes

## Mistake 1: Not Handling Cancel Result

Wrong:

```dart
final date = await showDatePicker(...);
selectedDate = date!;
```

If user cancels, `date` is `null`.

Correct:

```dart
if (date != null) {
  setState(() {
    selectedDate = date;
  });
}
```

---

## Mistake 2: Using Only `keyboardType` for Restrictions

Wrong:

```dart
TextField(
  keyboardType: TextInputType.number,
)
```

This shows a number keyboard, but it does not fully validate or format input.

Better:

```dart
TextField(
  keyboardType: TextInputType.number,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
  ],
)
```

---

## Mistake 3: Not Disposing FocusNodes

Wrong:

```dart
final FocusNode emailFocusNode = FocusNode();
```

No dispose.

Correct:

```dart
@override
void dispose() {
  emailFocusNode.dispose();
  super.dispose();
}
```

---

## Mistake 4: Calling `setState()` After Async Without Checking `mounted`

For longer async work, check `mounted`.

```dart
if (!mounted) return;

setState(() {
  selectedDate = date;
});
```

This is especially useful after file uploads or slow operations.

---

## Mistake 5: Forgetting Platform Permissions

`image_picker` may require platform setup for camera/gallery behavior depending on platform and OS version. Always read the package setup section for Android/iOS before production release. ([Dart packages][3])

---

# 14. Best Practices

```txt
Use showDatePicker for calendar date selection.
Use showTimePicker for time selection.
Always check null after picker dialogs.
Use file_picker for documents/PDF/files.
Use image_picker for camera/gallery images.
Compress images before upload using imageQuality/maxWidth/maxHeight.
Use inputFormatters to restrict typing.
Use keyboardType to improve keyboard UX.
Use FocusNode to move between fields.
Dispose controllers and FocusNodes.
Hide keyboard before submitting forms.
Use SingleChildScrollView for forms to avoid keyboard overflow.
```

---

# 15. Quick Comparison Table

| Concept            | Main Use                     |
| ------------------ | ---------------------------- |
| `showDatePicker()` | Select date                  |
| `showTimePicker()` | Select time                  |
| `file_picker`      | Pick documents/files         |
| `image_picker`     | Pick image/camera media      |
| `inputFormatters`  | Restrict/format user typing  |
| `keyboardType`     | Show correct keyboard layout |
| `FocusNode`        | Control field focus          |
| `requestFocus()`   | Move focus to another field  |
| `unfocus()`        | Hide keyboard/remove focus   |

---

# 16. Practice Tasks

## Task 1: Date of Birth Picker

Create a form field where user selects DOB using `showDatePicker()`.

Validation:

```txt
DOB should not be empty.
DOB cannot be future date.
```

---

## Task 2: Appointment Picker

Create a screen where user selects:

```txt
Appointment date
Appointment time
```

Display selected values on screen.

---

## Task 3: Resume Upload

Use `file_picker` to pick only:

```txt
pdf
doc
docx
```

Show selected file name.

---

## Task 4: Profile Image Picker

Use `image_picker` to select profile image from gallery.

Show image inside `CircleAvatar`.

---

## Task 5: Phone Number Formatter

Create phone field using:

```txt
TextInputType.phone
FilteringTextInputFormatter.digitsOnly
LengthLimitingTextInputFormatter(10)
```

Validate exactly 10 digits.

---

## Task 6: Focus Flow

Create 3 fields:

```txt
Name
Email
Password
```

Pressing keyboard “Next” should move focus to the next field.

Pressing “Done” should hide keyboard.

---

# 17. Final Summary

Use this decision guide:

```txt
Need date?
Use showDatePicker().

Need time?
Use showTimePicker().

Need PDF/document?
Use file_picker.

Need camera/gallery image?
Use image_picker.

Need restrict typing?
Use inputFormatters.

Need better keyboard layout?
Use keyboardType.

Need move between fields?
Use FocusNode and requestFocus().

Need hide keyboard?
Use FocusScope.of(context).unfocus().
```

Most real-world forms combine all of these:

```txt
TextFormField
Date picker
Time picker
File picker
Image picker
Input formatter
Keyboard type
Focus handling
Validation
```

These concepts are essential for building professional registration forms, booking forms, doctor profile forms, product upload forms, job application forms, and profile update screens.

[1]: https://api.flutter.dev/flutter/material/showDatePicker.html "showDatePicker function - material library - Dart API"
[2]: https://pub.dev/packages/file_picker "file_picker | Flutter package"
[3]: https://pub.dev/packages/image_picker "image_picker | Flutter package"
[4]: https://api.flutter.dev/flutter/services/TextInputFormatter-class.html "TextInputFormatter class - services library - Dart API"
[5]: https://api.flutter.dev/flutter/material/TextField/keyboardType.html "keyboardType property - TextField class - material library"
[6]: https://docs.flutter.dev/ui/interactivity/focus "Understanding Flutter's keyboard focus system"

---

⬅️ [Previous: Module 16](../16-Forms&Inputs/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 18](../18-Material3&Cupertino/Readme.md) ➡️
