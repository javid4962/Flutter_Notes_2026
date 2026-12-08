// Keeps compatibility across both Flutter stable and 3.47+ pre-release channels.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Shared state controller using Flutter's built-in ChangeNotifier (Module 29).
class PlaygroundCartController extends ChangeNotifier {
  final List<(String title, double price)> _items = [];

  List<(String title, double price)> get items => List.unmodifiable(_items);
  int get count => _items.length;
  double get total => _items.fold(0.0, (sum, item) => sum + item.$2);

  void addCourse(String title, double price) {
    _items.add((title, price));
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

/// Demonstrates reactive UI updates without extra state packages.
class StateCartDemo extends StatefulWidget {
  const StateCartDemo({super.key});

  @override
  State<StateCartDemo> createState() => _StateCartDemoState();
}

class _StateCartDemoState extends State<StateCartDemo> {
  final _cart = PlaygroundCartController();

  static const _catalog = [
    ('Flutter Layout Mastery', 19.0),
    ('Riverpod & Clean Arch', 29.0),
    ('AI Agents in Dart', 39.0),
  ];

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListenableBuilder(
          listenable: _cart,
          builder: (context, _) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Cart (${_cart.count}) — \$${_cart.total.toStringAsFixed(0)}',
                    key: const Key('cart_summary_text'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton(
                    key: const Key('cart_clear_btn'),
                    onPressed: _cart.count == 0 ? null : _cart.clear,
                    child: const Text('Clear'),
                  ),
                ],
              ),
            );
          },
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _catalog.length,
            itemBuilder: (context, index) {
              final (title, price) = _catalog[index];
              return Card(
                child: ListTile(
                  title: Text(title),
                  subtitle: Text('\$${price.toStringAsFixed(0)}'),
                  trailing: FilledButton.tonal(
                    key: Key('add_course_$index'),
                    onPressed: () => _cart.addCourse(title, price),
                    child: const Text('Add'),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
