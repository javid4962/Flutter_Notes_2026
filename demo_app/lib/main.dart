// Keeps compatibility across both Flutter stable and 3.47+ pre-release channels.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'demos/ai_chat_demo.dart';
import 'demos/animations_paint_demo.dart';
import 'demos/core_widgets_demo.dart';
import 'demos/forms_validation_demo.dart';
import 'demos/state_cart_demo.dart';

void main() {
  runApp(const FlutterNotesPlaygroundApp());
}

/// Interactive Material 3 playground companion for Flutter Notes 2026.
class FlutterNotesPlaygroundApp extends StatefulWidget {
  const FlutterNotesPlaygroundApp({super.key});

  @override
  State<FlutterNotesPlaygroundApp> createState() =>
      _FlutterNotesPlaygroundAppState();
}

class _FlutterNotesPlaygroundAppState extends State<FlutterNotesPlaygroundApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Notes 2026 Playground',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: PlaygroundHomePage(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

/// Top-level shell switching across 5 hands-on curriculum demos.
class PlaygroundHomePage extends StatefulWidget {
  const PlaygroundHomePage({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<PlaygroundHomePage> createState() => _PlaygroundHomePageState();
}

class _PlaygroundHomePageState extends State<PlaygroundHomePage> {
  int _selectedIndex = 0;

  static const _titles = [
    'Layout & Constraints (09–11)',
    'Forms & Validation (16)',
    'Animations & Paint (22–23)',
    'State & Cart (29)',
    'AI Chat & Tools (41–42)',
  ];

  static const _pages = [
    CoreWidgetsDemo(),
    FormsValidationDemo(),
    AnimationsPaintDemo(),
    StateCartDemo(),
    OfflineAiChatDemo(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          IconButton(
            key: const Key('theme_toggle_btn'),
            tooltip: widget.isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.widgets_outlined), label: 'Layout'),
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Forms'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Motion'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'State'),
          NavigationDestination(icon: Icon(Icons.smart_toy_outlined), label: 'AI Chat'),
        ],
      ),
    );
  }
}
