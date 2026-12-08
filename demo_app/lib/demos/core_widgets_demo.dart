// Keeps compatibility across both Flutter stable and 3.47+ pre-release channels.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Interactive BoxConstraints and flex ratio playground (Modules 09–11).
class CoreWidgetsDemo extends StatefulWidget {
  const CoreWidgetsDemo({super.key});

  @override
  State<CoreWidgetsDemo> createState() => _CoreWidgetsDemoState();
}

class _CoreWidgetsDemoState extends State<CoreWidgetsDemo> {
  double _boxWidth = 140;
  int _leftFlex = 2;
  bool _useCenter = true;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final box = Container(
      width: _boxWidth,
      height: 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.primary),
      ),
      child: Text(
        '${_boxWidth.round()} × 84',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Constraints Go Down, Sizes Go Up',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Wrap child in Center (loose constraints)'),
                  value: _useCenter,
                  onChanged: (v) => setState(() => _useCenter = v),
                ),
                Slider(
                  value: _boxWidth,
                  min: 80,
                  max: 280,
                  divisions: 10,
                  label: '${_boxWidth.round()} px',
                  onChanged: (v) => setState(() => _boxWidth = v),
                ),
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _useCenter
                      ? Center(child: box)
                      : SizedBox.expand(child: box),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Row Expanded Flex Ratio ($_leftFlex : 1)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: _leftFlex,
                      child: Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('flex: $_leftFlex'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('flex: 1'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [1, 2, 3].map((ratio) {
                    return ChoiceChip(
                      label: Text('$ratio : 1'),
                      selected: _leftFlex == ratio,
                      onSelected: (_) => setState(() => _leftFlex = ratio),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
