import '../../../../data/models/parcel.dart';

class ReceiverSuggestion {
  const ReceiverSuggestion({required this.name, required this.phone});

  final String name;
  final String phone;
}

List<ReceiverSuggestion> receiverSuggestions(
  List<ParcelModel> parcels,
  String query, {
  required bool byPhone,
  int limit = 5,
}) {
  final term = byPhone
      ? query.replaceAll(RegExp(r'\D'), '')
      : query.trim().toLowerCase();
  if (term.length < 3) return const [];

  final matches = <ReceiverSuggestion>[];
  final seen = <String>{};
  for (final parcel in parcels) {
    final name = parcel.receiverName.trim();
    final phone = parcel.receiverPhone.trim();
    if (name.isEmpty || phone.isEmpty) continue;
    final normalizedPhone = phone.replaceAll(RegExp(r'\D'), '');
    final matchesQuery = byPhone
        ? normalizedPhone.contains(term)
        : name.toLowerCase().contains(term);
    if (!matchesQuery || !seen.add('${name.toLowerCase()}|$normalizedPhone')) {
      continue;
    }
    matches.add(ReceiverSuggestion(name: name, phone: phone));
    if (matches.length == limit) break;
  }
  return matches;
}
