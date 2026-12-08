import 'dart:math' as math;
// Keeps compatibility across both Flutter stable and 3.47+ pre-release channels.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Combines implicit AnimatedContainer with CustomPainter radial gauge (Modules 22–23).
class AnimationsPaintDemo extends StatefulWidget {
  const AnimationsPaintDemo({super.key});

  @override
  State<AnimationsPaintDemo> createState() => _AnimationsPaintDemoState();
}

class _AnimationsPaintDemoState extends State<AnimationsPaintDemo> {
  double _progress = 0.65;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'CustomPainter Radial Gauge (${(_progress * 100).round()}%)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 140,
                  height: 140,
                  child: CustomPaint(
                    painter: _RadialGaugePainter(
                      progress: _progress,
                      trackColor: colorScheme.surfaceContainerHighest,
                      activeColor: colorScheme.primary,
                    ),
                    child: Center(
                      child: Text(
                        '${(_progress * 100).round()}%',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ),
                ),
                Slider(
                  value: _progress,
                  onChanged: (v) => setState(() => _progress = v),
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
              children: [
                Text(
                  'Implicit AnimatedContainer',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutBack,
                  width: _expanded ? 240 : 140,
                  height: _expanded ? 90 : 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _expanded
                        ? colorScheme.primaryContainer
                        : colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(_expanded ? 24 : 10),
                  ),
                  child: Text(_expanded ? 'Expanded State' : 'Compact State'),
                ),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: const Text('Toggle Animation'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RadialGaugePainter extends CustomPainter {
  const _RadialGaugePainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 10;
    const strokeWidth = 12.0;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RadialGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}
