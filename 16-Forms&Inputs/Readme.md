# Flutter Form & Input Widgets

## Topics Covered

```txt
TextField
TextFormField
Form + GlobalKey
validation
DropdownButton
Checkbox
Radio
Switch
Slider
```

---

# 1. Introduction

Flutter forms are used to collect user input.

Common examples:

```txt
Login form
Registration form
Profile update form
Search box
Filter form
Settings screen
Survey form
Order form
Payment form
```

Flutter provides two common text input widgets: `TextField` and `TextFormField`. `TextField` is useful for simple input, while `TextFormField` is designed to work with `Form` validation and saving. ([Flutter][1])

---

# 2. `TextField`

## What is `TextField`?

`TextField` is used to take text input from the user.

Simple meaning:

```txt
TextField = input box for typing text
```

Use it for:

```txt
Search box
Chat message box
Simple note input
Username input without full form validation
```

Flutter’s `TextField` supports decoration, styling, keyboard type, obscure text, controllers, callbacks, and other input behavior. ([Flutter API Docs][2])

---

## Basic Example

```dart
TextField(
  decoration: InputDecoration(
    labelText: 'Name',
    hintText: 'Enter your name',
    border: OutlineInputBorder(),
  ),
)
```

---

## Common Properties

| Property       | Use                                 |
| -------------- | ----------------------------------- |
| `controller`   | Read or update text                 |
| `decoration`   | Label, hint, border, icons          |
| `keyboardType` | Text, number, email, phone keyboard |
| `obscureText`  | Hide password text                  |
| `maxLines`     | Multiple-line input                 |
| `onChanged`    | Called whenever text changes        |
| `onSubmitted`  | Called when user submits            |
| `enabled`      | Enable/disable field                |

---

## Example: Email TextField

```dart
final TextEditingController emailController = TextEditingController();

TextField(
  controller: emailController,
  keyboardType: TextInputType.emailAddress,
  decoration: const InputDecoration(
    labelText: 'Email',
    hintText: 'Enter your email',
    prefixIcon: Icon(Icons.email),
    border: OutlineInputBorder(),
  ),
)
```

To get the value:

```dart
String email = emailController.text;
```

---

## Password TextField

```dart
TextField(
  obscureText: true,
  decoration: const InputDecoration(
    labelText: 'Password',
    prefixIcon: Icon(Icons.lock),
    border: OutlineInputBorder(),
  ),
)
```

Use `obscureText: true` for passwords.

---

# 3. `TextEditingController`

## What is `TextEditingController`?

`TextEditingController` controls the text inside a `TextField` or `TextFormField`.

Use it to:

```txt
Read input value
Set initial value
Clear text
Listen to text changes
```

Example:

```dart
final TextEditingController nameController = TextEditingController();

TextField(
  controller: nameController,
)
```

Read value:

```dart
print(nameController.text);
```

Clear value:

```dart
nameController.clear();
```

---

## Important: Dispose Controller

In a `StatefulWidget`, dispose controllers when the screen is removed.

```dart
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: emailController,
    );
  }
}
```

---

# 4. `TextFormField`

## What is `TextFormField`?

`TextFormField` is a `TextField` wrapped with `FormField`.

Simple meaning:

```txt
TextFormField = TextField with form validation support
```

Flutter’s API describes `TextFormField` as a convenience widget that wraps `TextField` inside a `FormField`. It works well with `Form` because a form can save, reset, or validate multiple fields at once. ([Flutter API Docs][3])

---

## Basic Example

```dart
TextFormField(
  decoration: const InputDecoration(
    labelText: 'Email',
    border: OutlineInputBorder(),
  ),
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    return null;
  },
)
```

Important:

```txt
validator returns String → error message
validator returns null → valid input
```

---

# 5. `TextField` vs `TextFormField`

| Feature                      | `TextField` | `TextFormField`          |
| ---------------------------- | ----------- | ------------------------ |
| Basic text input             | Yes         | Yes                      |
| Works with `Form` validation | Manual      | Built-in                 |
| Has `validator`              | No          | Yes                      |
| Good for search/chat         | Yes         | Possible, but not needed |
| Good for login/register form | Possible    | Best choice              |
| Can use controller           | Yes         | Yes                      |

Use this simple rule:

```txt
Simple input → TextField
Form input with validation → TextFormField
```

---

# 6. `Form`

## What is `Form`?

`Form` groups multiple form fields together.

Simple meaning:

```txt
Form = parent widget that manages many form fields
```

Flutter’s `Form` is an optional container for grouping multiple form field widgets. A `GlobalKey` is commonly used to identify the `Form` and validate input. ([Flutter API Docs][4])

Example:

```dart
Form(
  child: Column(
    children: [
      TextFormField(),
      TextFormField(),
      ElevatedButton(),
    ],
  ),
)
```

---

# 7. `GlobalKey<FormState>`

## What is `GlobalKey<FormState>`?

`GlobalKey<FormState>` gives access to the state of a `Form`.

Simple meaning:

```txt
GlobalKey<FormState> = remote control for Form
```

Use it to call:

```txt
validate()
save()
reset()
```

Flutter’s form validation cookbook shows the common pattern: create a `Form` with a `GlobalKey`, add `TextFormField` validators, then validate from a button. ([Flutter][5])

---

## Basic Form Key

```dart
final GlobalKey<FormState> formKey = GlobalKey<FormState>();
```

Use it in `Form`:

```dart
Form(
  key: formKey,
  child: Column(
    children: [
      TextFormField(),
      ElevatedButton(),
    ],
  ),
)
```

Validate:

```dart
if (formKey.currentState!.validate()) {
  print('Form is valid');
}
```

`FormState.validate()` validates every descendant `FormField` and returns `true` when there are no errors. ([Flutter API Docs][6])

---

# 8. Form Validation

## What is Validation?

Validation checks whether user input is correct.

Examples:

```txt
Name should not be empty
Email should contain @
Password should be at least 6 characters
Phone number should have 10 digits
Age should be greater than 18
```

---

## Validator Example

```dart
TextFormField(
  decoration: const InputDecoration(
    labelText: 'Name',
    border: OutlineInputBorder(),
  ),
  validator: (value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    return null;
  },
)
```

---

## Email Validation Example

```dart
TextFormField(
  decoration: const InputDecoration(
    labelText: 'Email',
    border: OutlineInputBorder(),
  ),
  keyboardType: TextInputType.emailAddress,
  validator: (value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    if (!value.contains('@')) {
      return 'Enter a valid email';
    }

    return null;
  },
)
```

---

## Password Validation Example

```dart
TextFormField(
  decoration: const InputDecoration(
    labelText: 'Password',
    border: OutlineInputBorder(),
  ),
  obscureText: true,
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  },
)
```

---

# 8.5 `AutovalidateMode` (When Validation Runs)

Instead of validating only when clicking Submit, `Form` and `TextFormField` accept `autovalidateMode`:

| Mode | When Validation Runs |
| --- | --- |
| `AutovalidateMode.disabled` | Only when `formKey.currentState!.validate()` is called (default) |
| `AutovalidateMode.onUserInteraction` | Automatically after the user starts typing in a field (best UX!) |
| `AutovalidateMode.always` | Immediately on first build (shows red errors before user types) |
| `AutovalidateMode.onUnfocus` | When the field loses focus |

```dart
Form(
  key: formKey,
  autovalidateMode: AutovalidateMode.onUserInteraction,
  child: TextFormField(
    decoration: const InputDecoration(labelText: 'Email'),
    validator: (v) => (v == null || !v.contains('@')) ? 'Invalid email' : null,
  ),
)
```

---

# 9. Complete Login Form Example

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const FormDemoApp());
}

class FormDemoApp extends StatelessWidget {
  const FormDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginFormScreen(),
    );
  }
}

class LoginFormScreen extends StatefulWidget {
  const LoginFormScreen({super.key});

  @override
  State<LoginFormScreen> createState() => _LoginFormScreenState();
}

class _LoginFormScreenState extends State<LoginFormScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void login() {
    if (formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login form is valid'),
        ),
      );

      debugPrint('Email: ${emailController.text}');
      debugPrint('Password: ${passwordController.text}');
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Form'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'Enter your email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  }

                  if (!value.contains('@')) {
                    return 'Enter a valid email';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  hintText: 'Enter your password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Password is required';
                  }

                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: login,
                  child: const Text('Login'),
                ),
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

# 10. `DropdownButton`

## What is `DropdownButton`?

`DropdownButton` allows the user to select one value from a list.

Simple meaning:

```txt
DropdownButton = select one item from dropdown menu
```

Flutter’s `DropdownButton` is a Material Design button for selecting from a list of items. It shows the selected item and opens a menu for choosing another item. ([Flutter API Docs][7])

---

## Basic Dropdown Example

```dart
String selectedCourse = 'Flutter';

DropdownButton<String>(
  value: selectedCourse,
  items: const [
    DropdownMenuItem(
      value: 'Flutter',
      child: Text('Flutter'),
    ),
    DropdownMenuItem(
      value: 'Java',
      child: Text('Java'),
    ),
    DropdownMenuItem(
      value: 'Firebase',
      child: Text('Firebase'),
    ),
  ],
  onChanged: (value) {
    setState(() {
      selectedCourse = value!;
    });
  },
)
```

---

## Dropdown with List

```dart
final List<String> courses = ['Flutter', 'Java', 'Python', 'Firebase'];
String selectedCourse = 'Flutter';

DropdownButton<String>(
  value: selectedCourse,
  isExpanded: true,
  items: courses.map((course) {
    return DropdownMenuItem<String>(
      value: course,
      child: Text(course),
    );
  }).toList(),
  onChanged: (value) {
    setState(() {
      selectedCourse = value!;
    });
  },
)
```

---

## `DropdownButtonFormField`

For forms, prefer `DropdownButtonFormField`.

`DropdownButtonFormField` wraps a `DropdownButton` inside a `FormField`, so it can work with form validation, saving, and reset. ([Flutter API Docs][8])

```dart
DropdownButtonFormField<String>(
  decoration: const InputDecoration(
    labelText: 'Course',
    border: OutlineInputBorder(),
  ),
  value: selectedCourse,
  items: courses.map((course) {
    return DropdownMenuItem<String>(
      value: course,
      child: Text(course),
    );
  }).toList(),
  onChanged: (value) {
    setState(() {
      selectedCourse = value;
    });
  },
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Please select a course';
    }
    return null;
  },
)
```

---

## Material 3 `DropdownMenu` (Searchable Dropdown)

In Material 3, `DropdownMenu<T>` supports filtering/typing right inside the field:

```dart
DropdownMenu<String>(
  label: const Text('Course'),
  enableFilter: true,
  requestFocusOnTap: true,
  initialSelection: 'Flutter',
  dropdownMenuEntries: const [
    DropdownMenuEntry(value: 'Flutter', label: 'Flutter'),
    DropdownMenuEntry(value: 'Dart', label: 'Dart'),
    DropdownMenuEntry(value: 'Firebase', label: 'Firebase'),
  ],
  onSelected: (value) => debugPrint('Selected: $value'),
)
```

---

# 11. `Checkbox`

## What is Checkbox?

`Checkbox` is used for true/false selection.

Simple meaning:

```txt
Checkbox = yes/no or selected/not selected input
```

Flutter’s `Checkbox` does not maintain its own state. When the user changes it, the widget calls `onChanged`, and the parent should rebuild it with a new `value`. It can also support three values when `tristate` is enabled. ([Flutter API Docs][9])

---

## Basic Checkbox Example

```dart
bool acceptedTerms = false;

Checkbox(
  value: acceptedTerms,
  onChanged: (value) {
    setState(() {
      acceptedTerms = value ?? false;
    });
  },
)
```

---

## Checkbox with Text

```dart
Row(
  children: [
    Checkbox(
      value: acceptedTerms,
      onChanged: (value) {
        setState(() {
          acceptedTerms = value ?? false;
        });
      },
    ),
    const Text('I accept terms and conditions'),
  ],
)
```

---

## Better: `CheckboxListTile`

`CheckboxListTile` combines a checkbox with a label. The whole tile is interactive, so tapping anywhere on the row toggles the checkbox. ([Flutter API Docs][10])

```dart
CheckboxListTile(
  title: const Text('I accept terms and conditions'),
  value: acceptedTerms,
  onChanged: (value) {
    setState(() {
      acceptedTerms = value ?? false;
    });
  },
)
```

### `tristate` Checkbox (`true`, `false`, `null`)

Useful for "Select All" headers where some items are checked (`value == null` shows a dash `-`):

```dart
bool? selectAll = null; // null = indeterminate dash

Checkbox(
  tristate: true,
  value: selectAll,
  onChanged: (value) => setState(() => selectAll = value),
)
```

---

# 12. `Radio`

## What is Radio?

`Radio` is used when the user must select only one option from a group.

Simple meaning:

```txt
Radio = choose one option from many
```

Flutter’s `Radio` is used to select between mutually exclusive values. ([Flutter API Docs][11])

---

## Basic Radio Example

```dart
String selectedGender = 'Male';

Column(
  children: [
    RadioListTile<String>(
      title: const Text('Male'),
      value: 'Male',
      groupValue: selectedGender,
      onChanged: (value) {
        setState(() {
          selectedGender = value!;
        });
      },
    ),
    RadioListTile<String>(
      title: const Text('Female'),
      value: 'Female',
      groupValue: selectedGender,
      onChanged: (value) {
        setState(() {
          selectedGender = value!;
        });
      },
    ),
    RadioListTile<String>(
      title: const Text('Other'),
      value: 'Other',
      groupValue: selectedGender,
      onChanged: (value) {
        setState(() {
          selectedGender = value!;
        });
      },
    ),
  ],
)
```

---

## Important Radio Properties

| Property     | Meaning                           |
| ------------ | --------------------------------- |
| `value`      | Value of this radio option        |
| `groupValue` | Currently selected value in group |
| `onChanged`  | Called when selected              |
| `title`      | Label, in `RadioListTile`         |

Example:

```dart
value: 'Male',
groupValue: selectedGender,
```

Meaning:

```txt
If selectedGender == 'Male', this radio is selected.
```

---

# 13. `Switch`

## What is Switch?

`Switch` is used to turn a setting on or off.

Simple meaning:

```txt
Switch = ON/OFF control
```

Flutter’s `Switch` does not maintain state by itself. It calls `onChanged`, and the parent should rebuild it with the new `value`. ([Flutter API Docs][12])

---

## Basic Switch Example

```dart
bool notificationsEnabled = true;

Switch(
  value: notificationsEnabled,
  onChanged: (value) {
    setState(() {
      notificationsEnabled = value;
    });
  },
)
```

---

## Switch with ListTile

```dart
SwitchListTile(
  title: const Text('Enable Notifications'),
  subtitle: const Text('Receive app alerts and updates'),
  value: notificationsEnabled,
  onChanged: (value) {
    setState(() {
      notificationsEnabled = value;
    });
  },
)
```

---

## Checkbox vs Switch

| Checkbox                            | Switch                        |
| ----------------------------------- | ----------------------------- |
| Select/deselect item                | Turn setting on/off           |
| Good for forms                      | Good for settings             |
| Multiple checkboxes can be selected | Usually one setting           |
| Example: accept terms               | Example: enable notifications |

---

# 14. `Slider`

## What is Slider?

`Slider` is used to select a numeric value from a range.

Simple meaning:

```txt
Slider = drag control for choosing number
```

Flutter’s `Slider` can select from a continuous range or a discrete range. If `divisions` is provided, the slider moves in fixed steps. ([Flutter API Docs][13])

---

## Basic Slider Example

```dart
double volume = 50;

Slider(
  value: volume,
  min: 0,
  max: 100,
  onChanged: (value) {
    setState(() {
      volume = value;
    });
  },
)
```

---

## Slider with Divisions and Label

```dart
double rating = 3;

Slider(
  value: rating,
  min: 1,
  max: 5,
  divisions: 4,
  label: rating.round().toString(),
  onChanged: (value) {
    setState(() {
      rating = value;
    });
  },
)
```

---

## `RangeSlider` (Min & Max Range Selection)

`RangeSlider` provides two draggable thumbs (great for price filters):

```dart
RangeValues priceRange = const RangeValues(200, 1500);

RangeSlider(
  values: priceRange,
  min: 0,
  max: 3000,
  divisions: 30,
  labels: RangeLabels(
    '₹${priceRange.start.round()}',
    '₹${priceRange.end.round()}',
  ),
  onChanged: (newRange) {
    setState(() => priceRange = newRange);
  },
)
```

Here:

```txt
min = 1
max = 5
divisions = 4
values = 1, 2, 3, 4, 5
```

The slider’s `label` can display the selected value above the slider when the value indicator is shown. ([Flutter API Docs][14])

---

## When to Use Slider

Use it for:

```txt
Volume
Brightness
Price range
Distance filter
Age filter
Rating
Progress setting
Quantity range
```

---

# 15. Complete Form Example with All Inputs

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const FullInputDemoApp());
}

class FullInputDemoApp extends StatelessWidget {
  const FullInputDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RegistrationFormScreen(),
    );
  }
}

class RegistrationFormScreen extends StatefulWidget {
  const RegistrationFormScreen({super.key});

  @override
  State<RegistrationFormScreen> createState() => _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends State<RegistrationFormScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  final List<String> courses = ['Flutter', 'Java', 'Python', 'Firebase'];

  String? selectedCourse;
  String selectedGender = 'Male';
  bool acceptedTerms = false;
  bool notificationsEnabled = true;
  double experience = 1;

  void submitForm() {
    if (!acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept terms and conditions'),
        ),
      );
      return;
    }

    if (formKey.currentState!.validate()) {
      debugPrint('Name: ${nameController.text}');
      debugPrint('Email: ${emailController.text}');
      debugPrint('Course: $selectedCourse');
      debugPrint('Gender: $selectedGender');
      debugPrint('Experience: ${experience.round()} years');
      debugPrint('Notifications: $notificationsEnabled');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration successful'),
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registration Form'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  }

                  if (!value.contains('@')) {
                    return 'Enter a valid email';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: selectedCourse,
                decoration: const InputDecoration(
                  labelText: 'Select Course',
                  border: OutlineInputBorder(),
                ),
                items: courses.map((course) {
                  return DropdownMenuItem<String>(
                    value: course,
                    child: Text(course),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCourse = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a course';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              const Text(
                'Gender',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              RadioListTile<String>(
                title: const Text('Male'),
                value: 'Male',
                groupValue: selectedGender,
                onChanged: (value) {
                  setState(() {
                    selectedGender = value!;
                  });
                },
              ),

              RadioListTile<String>(
                title: const Text('Female'),
                value: 'Female',
                groupValue: selectedGender,
                onChanged: (value) {
                  setState(() {
                    selectedGender = value!;
                  });
                },
              ),

              RadioListTile<String>(
                title: const Text('Other'),
                value: 'Other',
                groupValue: selectedGender,
                onChanged: (value) {
                  setState(() {
                    selectedGender = value!;
                  });
                },
              ),

              const SizedBox(height: 12),

              SwitchListTile(
                title: const Text('Enable Notifications'),
                subtitle: const Text('Receive course updates'),
                value: notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    notificationsEnabled = value;
                  });
                },
              ),

              const SizedBox(height: 12),

              Text(
                'Experience: ${experience.round()} years',
                style: const TextStyle(fontSize: 16),
              ),

              Slider(
                value: experience,
                min: 0,
                max: 10,
                divisions: 10,
                label: '${experience.round()} years',
                onChanged: (value) {
                  setState(() {
                    experience = value;
                  });
                },
              ),

              CheckboxListTile(
                title: const Text('I accept terms and conditions'),
                value: acceptedTerms,
                onChanged: (value) {
                  setState(() {
                    acceptedTerms = value ?? false;
                  });
                },
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: submitForm,
                  child: const Text('Register'),
                ),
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

# 16. Input Widgets Comparison

| Widget                    | Main Use                         |
| ------------------------- | -------------------------------- |
| `TextField`               | Simple text input                |
| `TextFormField`           | Text input with validation       |
| `Form`                    | Groups multiple fields           |
| `GlobalKey<FormState>`    | Access form state                |
| `DropdownButton`          | Select one item from dropdown    |
| `DropdownButtonFormField` | Dropdown with form validation    |
| `Checkbox`                | True/false or multiple selection |
| `Radio`                   | Select one from multiple options |
| `Switch`                  | On/off setting                   |
| `Slider`                  | Select numeric value from range  |

---

# 17. Common Beginner Mistakes

## Mistake 1: Using `TextField` when validation is needed

Not best:

```dart
TextField()
```

Better:

```dart
TextFormField(
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Required';
    }
    return null;
  },
)
```

---

## Mistake 2: Forgetting `Form` widget

Wrong:

```dart
TextFormField(
  validator: (value) {
    return 'Error';
  },
)
```

This field has validation logic, but no form is validating it.

Correct:

```dart
Form(
  key: formKey,
  child: TextFormField(
    validator: (value) {
      return null;
    },
  ),
)
```

---

## Mistake 3: Forgetting `setState()`

Wrong:

```dart
onChanged: (value) {
  acceptedTerms = value!;
}
```

Correct:

```dart
onChanged: (value) {
  setState(() {
    acceptedTerms = value!;
  });
}
```

Without `setState()`, the UI may not update.

---

## Mistake 4: Dropdown value not matching items

Wrong:

```dart
String selectedCourse = 'React';

DropdownButton(
  value: selectedCourse,
  items: const [
    DropdownMenuItem(value: 'Flutter', child: Text('Flutter')),
    DropdownMenuItem(value: 'Java', child: Text('Java')),
  ],
)
```

Problem:

```txt
selectedCourse is React, but React is not in dropdown items.
```

Correct:

```dart
String selectedCourse = 'Flutter';
```

or use nullable:

```dart
String? selectedCourse;
```

---

## Mistake 5: Not disposing controllers

Wrong:

```dart
final controller = TextEditingController();
```

No dispose.

Correct:

```dart
@override
void dispose() {
  controller.dispose();
  super.dispose();
}
```

---

# 18. Best Practices

```txt
Use TextFormField inside Form for login/register screens.
Use GlobalKey<FormState> to validate complete forms.
Keep validation messages simple and clear.
Use DropdownButtonFormField when dropdown is part of a form.
Use CheckboxListTile instead of separate Checkbox + Text for better tap area.
Use RadioListTile for clean radio UI.
Use SwitchListTile for settings screens.
Use Slider for numeric ranges.
Dispose TextEditingController in StatefulWidget.
Use SingleChildScrollView for forms to avoid keyboard overflow.
```

---

# 19. Practice Tasks

## Task 1: Login Form

Create a login form with:

```txt
Email
Password
Login button
```

Validation:

```txt
Email required
Email must contain @
Password required
Password minimum 6 characters
```

---

## Task 2: Registration Form

Create a registration form with:

```txt
Name
Email
Course dropdown
Gender radio buttons
Accept terms checkbox
Register button
```

---

## Task 3: Settings Screen

Create a settings screen using:

```txt
SwitchListTile for notifications
SwitchListTile for dark mode
Slider for font size
DropdownButton for language
```

---

## Task 4: Food Filter UI

Create a filter screen using:

```txt
DropdownButton for category
CheckboxListTile for veg/non-veg
RadioListTile for delivery type
Slider for price range
```

---

# 20. Quick Revision

```txt
TextField
Simple text input.

TextFormField
Text input with validation support.

Form
Groups multiple form fields.

GlobalKey<FormState>
Used to validate, save, or reset a form.

validation
Checks if user input is correct.

DropdownButton
Select one value from a list.

Checkbox
True/false or multi-select input.

Radio
Select only one option from a group.

Switch
Turn setting on/off.

Slider
Select numeric value from a range.
```

---

# 21. Final Summary

Use this decision guide:

```txt
Need simple input?
Use TextField.

Need validation?
Use TextFormField inside Form.

Need to validate all fields?
Use GlobalKey<FormState>.

Need one option from dropdown?
Use DropdownButton or DropdownButtonFormField.

Need yes/no selection?
Use Checkbox.

Need one option from many?
Use Radio.

Need on/off setting?
Use Switch.

Need numeric range?
Use Slider.
```

Most real Flutter forms follow this structure:

```dart
Form(
  key: formKey,
  child: Column(
    children: [
      TextFormField(...),
      DropdownButtonFormField(...),
      CheckboxListTile(...),
      ElevatedButton(
        onPressed: () {
          if (formKey.currentState!.validate()) {
            // submit form
          }
        },
        child: Text('Submit'),
      ),
    ],
  ),
)
```

This is the foundation for login forms, registration forms, profile update forms, filter screens, checkout pages, and settings screens.

---

# Quick Check & Interview Questions

<details>
<summary>1. Why does TextFormField work inside Form.currentState.validate() while plain TextField does not?</summary>

`TextFormField` wraps `TextField` inside a `FormField`, registering itself with the nearest ancestor `Form` so calling `_formKey.currentState!.validate()` runs every field's `validator` in one call.

</details>

<details>
<summary>2. Why must every TextEditingController be disposed in State.dispose()?</summary>

`TextEditingController` holds listeners attached to input channels and focus objects; failing to call `.dispose()` retains memory after the screen pops.

</details>

[1]: https://docs.flutter.dev/cookbook/forms/text-input "Create and style a text field"
[2]: https://api.flutter.dev/flutter/material/TextField-class.html "TextField class - material library - Dart API"
[3]: https://api.flutter.dev/flutter/material/TextFormField-class.html "TextFormField class - material library - Dart API"
[4]: https://api.flutter.dev/flutter/widgets/Form-class.html "Form class - widgets library - Dart API"
[5]: https://docs.flutter.dev/cookbook/forms/validation "Build a form with validation"
[6]: https://api.flutter.dev/flutter/widgets/FormState/validate.html "validate method - FormState class - widgets library - Dart API"
[7]: https://api.flutter.dev/flutter/material/DropdownButton-class.html "DropdownButton class - material library - Dart API"
[8]: https://api.flutter.dev/flutter/material/DropdownButtonFormField-class.html "DropdownButtonFormField class - material library - Dart API"
[9]: https://api.flutter.dev/flutter/material/Checkbox-class.html "Checkbox class - material library - Dart API"
[10]: https://api.flutter.dev/flutter/material/CheckboxListTile-class.html "CheckboxListTile class - material library - Dart API"
[11]: https://api.flutter.dev/flutter/material/Radio-class.html "Radio class - material library - Dart API"
[12]: https://api.flutter.dev/flutter/material/Switch-class.html "Switch class - material library - Dart API"
[13]: https://api.flutter.dev/flutter/material/Slider-class.html "Slider class - material library - Dart API"
[14]: https://api.flutter.dev/flutter/material/Slider/label.html "label property - Slider class - material library - Dart API"

---

⬅️ [Previous: Module 15](../15-Overlays&Feedbacks/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 17](../17-Pickers&Device_inputs/Readme.md) ➡️
