List<String> splitParcelTypeSuggestions(String value) {
  final text = value.trim();
  if (text.isEmpty) return const [];

  final parts = <String>[];
  final weightOnly = RegExp(r'^[0-9]+(?:\.[0-9]+)?kg$', caseSensitive: false);
  final endingWeight = RegExp(r'[0-9]+(?:\.[0-9]+)?kg$', caseSensitive: false);
  var itemPrefix = '';
  var start = 0;
  for (final match in RegExp('kg', caseSensitive: false).allMatches(text)) {
    final part = text.substring(start, match.end).trim();
    if (part.isNotEmpty) {
      if (weightOnly.hasMatch(part)) {
        parts.add('$itemPrefix$part');
      } else {
        parts.add(part);
        final weight = endingWeight.firstMatch(part);
        if (weight != null) {
          itemPrefix = part.substring(0, weight.start).trim();
        }
      }
    }
    start = match.end;
  }
  final remainder = text.substring(start).trim();
  if (remainder.isNotEmpty) parts.add(remainder);
  return parts;
}

List<String> remainingParcelTypeSuggestions(
  String parentType,
  Iterable<String> usedTypes,
) {
  final usedCounts = <String, int>{};
  for (final type in usedTypes) {
    for (final part in splitParcelTypeSuggestions(type)) {
      final key = part.toLowerCase();
      usedCounts[key] = (usedCounts[key] ?? 0) + 1;
    }
  }
  final remaining = <String>[];
  for (final part in splitParcelTypeSuggestions(parentType)) {
    final key = part.toLowerCase();
    final count = usedCounts[key] ?? 0;
    if (count > 0) {
      usedCounts[key] = count - 1;
    } else {
      remaining.add(part);
    }
  }
  return remaining;
}
