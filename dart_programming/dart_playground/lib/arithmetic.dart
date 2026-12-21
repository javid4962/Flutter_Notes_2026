/// Split a nonnegative quantity into full groups and leftover units.
({int full, int left}) splitUnits(int count, int capacity) {
  if (count < 0) {
    throw ArgumentError.value(count, 'count', 'must be nonnegative');
  }
  if (capacity <= 0) {
    throw ArgumentError.value(capacity, 'capacity', 'must be positive');
  }
  return (full: count ~/ capacity, left: count % capacity);
}

/// Include a final partial page or carton. Empty input needs no containers.
int containersNeeded(int count, int capacity) {
  final parts = splitUnits(count, capacity);
  return parts.full + (parts.left == 0 ? 0 : 1);
}

String formatDuration(int totalSeconds) {
  final hours = splitUnits(totalSeconds, 3600);
  final minutes = splitUnits(hours.left, 60);
  return '${hours.full}h ${minutes.full}m ${minutes.left}s';
}
