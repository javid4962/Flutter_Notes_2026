# Flutter Navigation & App Structure Widgets

## Topics :

```txt
AppBar
BottomNavigationBar
NavigationBar (Material 3)
NavigationRail
Drawer
TabBar
FloatingActionButton
```

---

# 1. Introduction

Most Flutter apps need a basic screen structure:

```txt
Top navigation     → AppBar
Bottom navigation  → BottomNavigationBar / NavigationBar
Side navigation    → Drawer / NavigationRail
Tab navigation     → TabBar
Primary action     → FloatingActionButton
```

In Flutter, these widgets are commonly placed inside `Scaffold`. `Scaffold` provides standard Material Design layout slots such as `appBar`, `body`, `drawer`, `bottomNavigationBar`, and `floatingActionButton`. ([Flutter API Docs][1])

Basic structure:

```dart
Scaffold(
  appBar: AppBar(),
  drawer: Drawer(),
  body: Widget(),
  bottomNavigationBar: Widget(),
  floatingActionButton: FloatingActionButton(),
)
```

---

# 2. `AppBar`

## What is `AppBar`?

`AppBar` is the top bar of a screen. It usually contains the screen title, menu icon, back button, search button, cart icon, notification icon, or other actions.

Flutter’s official API says app bars are typically used in `Scaffold.appBar`, which places the app bar as a fixed-height widget at the top of the screen. ([Flutter API Docs][2])

---

## Basic Example

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Home'),
  ),
  body: const Center(
    child: Text('Home Screen'),
  ),
)
```

---

## Common Properties

| Property          | Use                                      |
| ----------------- | ---------------------------------------- |
| `title`           | Shows title in app bar                   |
| `leading`         | Left-side widget, usually menu/back icon |
| `actions`         | Right-side icons/buttons                 |
| `backgroundColor` | AppBar color                             |
| `centerTitle`     | Centers title                            |
| `elevation`       | Shadow under AppBar                      |
| `bottom`          | Usually used for `TabBar`                |

---

## AppBar with Actions

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Products'),
    centerTitle: true,
    leading: const Icon(Icons.menu),
    actions: [
      IconButton(
        icon: const Icon(Icons.search),
        onPressed: () {
          debugPrint('Search clicked');
        },
      ),
      IconButton(
        icon: const Icon(Icons.shopping_cart),
        onPressed: () {
          debugPrint('Cart clicked');
        },
      ),
    ],
  ),
  body: const Center(
    child: Text('Product List'),
  ),
)
```

---

# 3. `BottomNavigationBar`

## What is `BottomNavigationBar`?

`BottomNavigationBar` is a bottom navigation widget used to switch between a small number of main screens.

Flutter’s API describes it as a Material widget displayed at the bottom of an app for selecting among a small number of views, typically between three and five. The docs also mention that `NavigationBar` is the updated component preferred for Material 3 apps. ([Flutter API Docs][3])

---

## Basic Example

```dart
class BottomNavExample extends StatefulWidget {
  const BottomNavExample({super.key});

  @override
  State<BottomNavExample> createState() => _BottomNavExampleState();
}

class _BottomNavExampleState extends State<BottomNavExample> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    Center(child: Text('Home Screen')),
    Center(child: Text('Search Screen')),
    Center(child: Text('Profile Screen')),
  ];

  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BottomNavigationBar'),
      ),
      body: screens[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
```

---

## Important Properties

| Property              | Use                        |
| --------------------- | -------------------------- |
| `items`               | Navigation items           |
| `currentIndex`        | Selected item index        |
| `onTap`               | Called when item is tapped |
| `selectedItemColor`   | Selected item color        |
| `unselectedItemColor` | Unselected item color      |
| `showUnselectedLabels`| Show/hide inactive labels  |
| `type`                | `fixed` or `shifting` behavior |

### Important Note: `BottomNavigationBarType.fixed` vs `.shifting`

When you add **4 or more items**, `BottomNavigationBar` automatically switches to `BottomNavigationBarType.shifting` (white background, hidden unselected labels). To keep a consistent color and always show all labels, explicitly set `type: BottomNavigationBarType.fixed`:

```dart
BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  currentIndex: selectedIndex,
  selectedItemColor: Colors.indigo,
  unselectedItemColor: Colors.grey,
  showUnselectedLabels: true,
  onTap: onItemTapped,
  items: const [
    BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
    BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
    BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
    BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
  ],
)
```

---

## When to Use `BottomNavigationBar`

Use it for main app sections like:

```txt
Home
Search
Orders
Cart
Profile
```

Avoid using it for too many destinations. Three to five items is the common range.

---

# 4. `NavigationBar` Material 3

## What is `NavigationBar`?

`NavigationBar` is the Material 3 replacement for `BottomNavigationBar`.

Flutter’s API describes `NavigationBar` as the Material 3 navigation bar component that provides a persistent way to switch between primary destinations in an app. ([Flutter API Docs][4])

---

## Material 3 Setup

```dart
MaterialApp(
  theme: ThemeData(
    useMaterial3: true,
  ),
  home: const NavigationBarExample(),
)
```

---

## Basic Example

```dart
class NavigationBarExample extends StatefulWidget {
  const NavigationBarExample({super.key});

  @override
  State<NavigationBarExample> createState() => _NavigationBarExampleState();
}

class _NavigationBarExampleState extends State<NavigationBarExample> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    Center(child: Text('Home')),
    Center(child: Text('Orders')),
    Center(child: Text('Profile')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Material 3 NavigationBar')),
      body: screens[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
```

---

## `BottomNavigationBar` vs `NavigationBar`

| `BottomNavigationBar`          | `NavigationBar`                   |
| ------------------------------ | --------------------------------- |
| Material 2 style               | Material 3 style                  |
| Uses `BottomNavigationBarItem` | Uses `NavigationDestination`      |
| Uses `currentIndex`            | Uses `selectedIndex`              |
| Uses `onTap`                   | Uses `onDestinationSelected`      |
| Good for older apps            | Preferred for new Material 3 apps |

---

# 5. `NavigationRail`

## What is `NavigationRail`?

`NavigationRail` is a side navigation widget. It is usually used on tablets, desktop apps, web layouts, or landscape screens.

Flutter’s API says `NavigationRail` is intended for wide viewports such as desktop web or tablet landscape layouts. For smaller mobile portrait layouts, `BottomNavigationBar` is recommended instead. ([Flutter API Docs][5])

---

## Basic Example

```dart
class NavigationRailExample extends StatefulWidget {
  const NavigationRailExample({super.key});

  @override
  State<NavigationRailExample> createState() => _NavigationRailExampleState();
}

class _NavigationRailExampleState extends State<NavigationRailExample> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    Center(child: Text('Dashboard')),
    Center(child: Text('Messages')),
    Center(child: Text('Settings')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.all,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.message_outlined),
                selectedIcon: Icon(Icons.message),
                label: Text('Messages'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: Text('Settings'),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: screens[selectedIndex],
          ),
        ],
      ),
    );
  }
}
```

---

## When to Use `NavigationRail`

Use it for wide viewports (tablets, desktop, web dashboards).

### `NavigationRail` Properties: `extended`, `labelType`, `leading`, and `trailing`

```dart
NavigationRail(
  selectedIndex: selectedIndex,
  extended: MediaQuery.sizeOf(context).width >= 1000, // Expands rail into full sidebar
  labelType: NavigationRailLabelType.none, // Must be .none when extended is true
  leading: FloatingActionButton(
    elevation: 0,
    onPressed: () {},
    child: const Icon(Icons.add),
  ),
  trailing: const Expanded(
    child: Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Icon(Icons.logout),
      ),
    ),
  ),
  onDestinationSelected: (index) => setState(() => selectedIndex = index),
  destinations: const [
    NavigationRailDestination(icon: Icon(Icons.home), label: Text('Home')),
    NavigationRailDestination(icon: Icon(Icons.settings), label: Text('Settings')),
  ],
)
```

Common adaptive rule:

```txt
Mobile portrait       → NavigationBar / BottomNavigationBar
Tablet/Desktop width  → NavigationRail
Large desktop layout  → NavigationRail(extended: true) or NavigationDrawer
```

---

# 6. `Drawer`

## What is `Drawer`?

`Drawer` is a side panel that slides from the left side of the screen. It is commonly used for secondary navigation, profile info, settings, help, logout, and less frequently used app sections.

Flutter’s API says drawers are typically used with `Scaffold.drawer`; the drawer child is usually a `ListView`, often beginning with a `DrawerHeader`, followed by `ListTile` items. ([Flutter API Docs][6])

---

## Basic Example

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Drawer Example'),
  ),
  drawer: Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        const DrawerHeader(
          decoration: BoxDecoration(
            color: Colors.blue,
          ),
          child: Text(
            'Menu',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.home),
          title: const Text('Home'),
          onTap: () {
            debugPrint('Home clicked');
          },
        ),
        ListTile(
          leading: const Icon(Icons.settings),
          title: const Text('Settings'),
          onTap: () {
            debugPrint('Settings clicked');
          },
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () {
            debugPrint('Logout clicked');
          },
        ),
      ],
    ),
  ),
  body: const Center(
    child: Text('Home Screen'),
  ),
)
```

---

## Important Properties

| Property             | Use            |
| -------------------- | -------------- |
| `child`              | Drawer content |
| `DrawerHeader`       | Header area    |
| `ListTile`           | Menu item      |
| `Scaffold.drawer`    | Left drawer    |
| `Scaffold.endDrawer` | Right drawer   |

---

## Opening and Closing Drawer

A drawer automatically opens when the `AppBar` has a menu icon and `Scaffold.drawer` is provided.

To close drawer manually:

```dart
Navigator.pop(context);
```

Example:

```dart
ListTile(
  leading: const Icon(Icons.home),
  title: const Text('Home'),
  onTap: () {
    Navigator.pop(context);
  },
)
```

### Opening Drawer Programmatically & Material 3 `NavigationDrawer`

You can open a drawer from any button using `Scaffold.of(context).openDrawer()` (or `GlobalKey<ScaffoldState>`), and use `UserAccountsDrawerHeader` or Material 3's `NavigationDrawer`:

```dart
NavigationDrawer(
  selectedIndex: selectedIndex,
  onDestinationSelected: (index) {
    setState(() => selectedIndex = index);
    Navigator.pop(context);
  },
  children: const [
    UserAccountsDrawerHeader(
      accountName: Text('Javid'),
      accountEmail: Text('javid@example.com'),
      currentAccountPicture: CircleAvatar(child: Text('J')),
    ),
    NavigationDrawerDestination(icon: Icon(Icons.home), label: Text('Home')),
    NavigationDrawerDestination(icon: Icon(Icons.settings), label: Text('Settings')),
  ],
)
```

---

# 7. `TabBar`

## What is `TabBar`?

`TabBar` is used to switch between tabs inside the same screen. It is commonly placed under an `AppBar`.

Flutter’s API describes `TabBar` as a Material Design primary tab bar. It is typically created as `AppBar.bottom` and used together with `TabBarView`. ([Flutter API Docs][7])

---

## Basic Example with `DefaultTabController`

```dart
class TabBarExample extends StatelessWidget {
  const TabBarExample({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('TabBar Example'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.home), text: 'Home'),
              Tab(icon: Icon(Icons.favorite), text: 'Favorites'),
              Tab(icon: Icon(Icons.person), text: 'Profile'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Home Tab')),
            Center(child: Text('Favorites Tab')),
            Center(child: Text('Profile Tab')),
          ],
        ),
      ),
    );
  }
}
```

---

## Important Rule

The number of tabs must match the number of `TabBarView` children.

Correct:

```dart
DefaultTabController(
  length: 3,
  child: Scaffold(
    appBar: AppBar(
      bottom: const TabBar(
        tabs: [
          Tab(text: 'One'),
          Tab(text: 'Two'),
          Tab(text: 'Three'),
        ],
      ),
    ),
    body: const TabBarView(
      children: [
        Text('One'),
        Text('Two'),
        Text('Three'),
      ],
    ),
  ),
)
```

Wrong:

```txt
TabBar has 3 tabs
TabBarView has 2 children
```

This causes an error.

---

## Common Properties

| Property               | Use                                |
| ---------------------- | ---------------------------------- |
| `tabs`                 | List of tab widgets                |
| `isScrollable`         | Makes tabs horizontally scrollable |
| `indicatorColor`       | Underline indicator color          |
| `labelColor`           | Selected tab label color           |
| `unselectedLabelColor` | Unselected tab color               |
| `indicatorWeight`      | Thickness of indicator             |

---

## Scrollable TabBar

```dart
const TabBar(
  isScrollable: true,
  tabs: [
    Tab(text: 'All'),
    Tab(text: 'Flutter'),
    Tab(text: 'Dart'),
    Tab(text: 'Firebase'),
    Tab(text: 'UI'),
    Tab(text: 'Backend'),
  ],
)
```

Use `isScrollable: true` when there are many tabs.

---

## Explicit `TabController` (Programmatic Tab Switching)

When you want to switch tabs from a button or listen to tab changes, create a `TabController` with `SingleTickerProviderStateMixin`:

```dart
class CustomTabControllerExample extends StatefulWidget {
  const CustomTabControllerExample({super.key});

  @override
  State<CustomTabControllerExample> createState() => _CustomTabControllerExampleState();
}

class _CustomTabControllerExampleState extends State<CustomTabControllerExample>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TabController'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'All'), Tab(text: 'Active'), Tab(text: 'Done')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          Center(child: Text('All Tasks')),
          Center(child: Text('Active Tasks')),
          Center(child: Text('Done Tasks')),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tabController.animateTo(2), // Jump programmatically to "Done"
        child: const Icon(Icons.done_all),
      ),
    );
  }
}
```

---

# 8. `FloatingActionButton`

## What is `FloatingActionButton`?

`FloatingActionButton`, also called FAB, is a circular button that floats above the screen content. It is used for the most important primary action on a screen.

Flutter’s API describes it as a circular icon button that hovers over content to promote a primary action, and it is most commonly used in `Scaffold.floatingActionButton`. ([Flutter API Docs][8])

---

## Basic Example

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('FAB Example'),
  ),
  body: const Center(
    child: Text('Home Screen'),
  ),
  floatingActionButton: FloatingActionButton(
    onPressed: () {
      debugPrint('FAB clicked');
    },
    child: const Icon(Icons.add),
  ),
)
```

---

## FAB with Location

```dart
Scaffold(
  floatingActionButton: FloatingActionButton(
    onPressed: () {},
    child: const Icon(Icons.add),
  ),
  floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
)
```

---

## Extended FAB

```dart
FloatingActionButton.extended(
  onPressed: () {},
  icon: const Icon(Icons.add),
  label: const Text('Create'),
)
```

---

## When to Use FAB

Use FAB for one important action:

```txt
Add product
Create post
Start chat
Book appointment
Add task
Compose email
Scan QR
```

Avoid using FAB for secondary actions like settings, help, or logout.

## FAB Variants & Docked `BottomAppBar`

```dart
// 1. Small FAB
FloatingActionButton.small(onPressed: () {}, child: const Icon(Icons.edit))

// 2. Large FAB
FloatingActionButton.large(onPressed: () {}, child: const Icon(Icons.add))

// 3. Center-docked FAB with notched BottomAppBar
Scaffold(
  floatingActionButton: FloatingActionButton(
    onPressed: () {},
    child: const Icon(Icons.add),
  ),
  floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
  bottomNavigationBar: BottomAppBar(
    shape: const CircularNotchedRectangle(),
    notchMargin: 8,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        IconButton(icon: const Icon(Icons.home), onPressed: () {}),
        const SizedBox(width: 48),
        IconButton(icon: const Icon(Icons.person), onPressed: () {}),
      ],
    ),
  ),
)
```

---

# 9. Combined Example: AppBar + Drawer + NavigationBar + FAB

```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const NavigationDemoApp());
}

class NavigationDemoApp extends StatelessWidget {
  const NavigationDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    Center(child: Text('Home Screen')),
    Center(child: Text('Orders Screen')),
    Center(child: Text('Profile Screen')),
  ];

  final List<String> titles = const [
    'Home',
    'Orders',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[selectedIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              debugPrint('Notifications clicked');
            },
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                'My App Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  selectedIndex = 0;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long),
              title: const Text('Orders'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  selectedIndex = 1;
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Profile'),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  selectedIndex = 2;
                });
              },
            ),
          ],
        ),
      ),

      body: screens[selectedIndex],

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          debugPrint('Add clicked');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

---

# 10. Combined Example: AppBar + TabBar + FAB

```dart
class TabFabScreen extends StatelessWidget {
  const TabFabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Courses'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Flutter'),
              Tab(text: 'Java'),
              Tab(text: 'Firebase'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Flutter Course')),
            Center(child: Text('Java Course')),
            Center(child: Text('Firebase Course')),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Join'),
        ),
      ),
    );
  }
}
```

---

# 11. Which Navigation Widget Should You Use?

| Requirement                        | Best Widget             |
| ---------------------------------- | ----------------------- |
| Top screen title/actions           | `AppBar`                |
| Bottom main navigation, Material 2 | `BottomNavigationBar`   |
| Bottom main navigation, Material 3 | `NavigationBar`         |
| Tablet/desktop side navigation     | `NavigationRail`        |
| Hidden side menu                   | `Drawer`                |
| Tabs inside one screen             | `TabBar` + `TabBarView` |
| One primary screen action          | `FloatingActionButton`  |

---

# 12. Common Beginner Mistakes

## Mistake 1: Using too many bottom navigation items

Bad:

```txt
Home, Search, Orders, Cart, Profile, Settings, Help, Logout
```

Better:

```txt
Home, Search, Orders, Profile
```

Put extra options inside `Drawer` or settings screen.

---

## Mistake 2: Forgetting `setState()` for selected index

Wrong:

```dart
onTap: (index) {
  selectedIndex = index;
}
```

Correct:

```dart
onTap: (index) {
  setState(() {
    selectedIndex = index;
  });
}
```

---

## Mistake 3: Tab count mismatch

Wrong:

```txt
TabBar has 4 tabs
TabBarView has 3 screens
```

Correct:

```txt
TabBar length == TabBarView children length
```

---

## Mistake 4: Using FAB for every action

FAB should be used for the most important action only.

Good:

```txt
Add new item
Create post
Book appointment
```

Bad:

```txt
Settings
Logout
Help
About
```

---

## Mistake 5: Using `NavigationRail` on small mobile screens

Use:

```txt
Mobile portrait → NavigationBar / BottomNavigationBar
Tablet/Desktop  → NavigationRail
```

---

# 13. Best Practices

```txt
Use AppBar for screen title and important actions.
Use NavigationBar for new Material 3 apps.
Use BottomNavigationBar for older Material 2 apps.
Use NavigationRail for tablet, desktop, and web dashboards.
Use Drawer for secondary navigation and account/menu options.
Use TabBar for switching content within the same screen.
Use FloatingActionButton for one primary action.
Keep navigation simple and predictable.
Do not overload AppBar actions with too many icons.
```

---

# 14. Practice Tasks

## Task 1: AppBar Practice

Create an `AppBar` with:

```txt
Title
Search icon
Cart icon
Notification icon
```

---

## Task 2: Bottom Navigation

Create a screen with 3 tabs using `BottomNavigationBar`:

```txt
Home
Orders
Profile
```

Change screen content when item is tapped.

---

## Task 3: Material 3 NavigationBar

Create the same navigation using `NavigationBar` and `NavigationDestination`.

Use:

```dart
ThemeData(useMaterial3: true)
```

---

## Task 4: Drawer Menu

Create a drawer with:

```txt
DrawerHeader
Home
Profile
Settings
Logout
```

---

## Task 5: TabBar Screen

Create a course screen with tabs:

```txt
Flutter
Java
Firebase
```

Each tab should show different content.

---

## Task 6: NavigationRail

Create a desktop-style layout using:

```txt
NavigationRail
VerticalDivider
Expanded body
```

Destinations:

```txt
Dashboard
Messages
Settings
```

---

# 15. Quick Revision

```txt
AppBar
Top bar of the screen.

BottomNavigationBar
Material 2 bottom navigation for 3–5 main views.

NavigationBar
Material 3 bottom navigation component.

NavigationRail
Side navigation for tablets, desktop, and wide screens.

Drawer
Hidden side menu, usually opened from AppBar menu icon.

TabBar
Tabs inside a screen, commonly used with TabBarView.

FloatingActionButton
Floating primary action button.
```

---

# 16. Final Summary

Use this decision guide:

```txt
Need top title/actions?
Use AppBar.

Need bottom main navigation in Material 3?
Use NavigationBar.

Need bottom navigation in older Material 2 style?
Use BottomNavigationBar.

Need wide-screen side navigation?
Use NavigationRail.

Need hidden menu?
Use Drawer.

Need tabs inside the same screen?
Use TabBar + TabBarView.

Need one important action?
Use FloatingActionButton.
```

Most real Flutter apps combine them like this:

```dart
Scaffold(
  appBar: AppBar(
    title: const Text('Home'),
  ),
  drawer: Drawer(),
  body: screens[selectedIndex],
  bottomNavigationBar: NavigationBar(...),
  floatingActionButton: FloatingActionButton(...),
)
```

This structure is common in e-commerce apps, doctor apps, admin dashboards, food delivery apps, learning apps, and service-based Flutter applications.

[1]: https://api.flutter.dev/flutter/material/Scaffold-class.html "Scaffold class - material library - Dart API"
[2]: https://api.flutter.dev/flutter/material/AppBar-class.html "AppBar class - material library - Dart API"
[3]: https://api.flutter.dev/flutter/material/BottomNavigationBar-class.html "BottomNavigationBar class - material library - Dart API"
[4]: https://api.flutter.dev/flutter/material/NavigationBar-class.html "NavigationBar class - material library - Dart API"
[5]: https://api.flutter.dev/flutter/material/NavigationRail-class.html "NavigationRail class - material library - Dart API"
[6]: https://api.flutter.dev/flutter/material/Drawer-class.html "Drawer class - material library - Dart API"
[7]: https://api.flutter.dev/flutter/material/TabBar-class.html "TabBar class - material library - Dart API"
[8]: https://api.flutter.dev/flutter/material/FloatingActionButton-class.html "FloatingActionButton class - material library - Dart API"

---

⬅️ [Previous: Module 13](../13-Scrolling&Slivers/Readme.md) | 🏠 [Curriculum Index](../README.md) | [Next: Module 15](../15-Overlays&Feedbacks/Readme.md) ➡️
