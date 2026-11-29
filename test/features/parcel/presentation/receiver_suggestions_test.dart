import 'package:flutter_test/flutter_test.dart';
import 'package:tkt_parcel/data/models/enums/payment_status.dart';
import 'package:tkt_parcel/data/models/parcel.dart';
import 'package:tkt_parcel/features/parcel/presentation/widgets/receiver_suggestions.dart';

void main() {
  ParcelModel parcel(String name, String phone, int day) => ParcelModel.create(
    trackingId: 'TGI-260101-000$day',
    fromTown: 'Taunggyi',
    toTown: 'Lashio',
    cityCode: 'TGI',
    accountCode: '',
    senderName: 'Sender',
    senderPhone: '09111111111',
    receiverName: name,
    receiverPhone: phone,
    parcelType: 'Box',
    numberOfParcels: 1,
    totalCharges: 0,
    paymentStatus: PaymentStatus.unpaid,
    now: DateTime(2026, 1, day),
  );

  test('matches phone digits and keeps same-name different-phone entries', () {
    final results = receiverSuggestions(
      [
        parcel('Ma Su', '09 123 456', 3),
        parcel('Ma Su', '09 123 456', 2),
        parcel('Ma Su', '09 123 999', 1),
      ],
      '123',
      byPhone: true,
    );
    expect(results.map((item) => item.phone), ['09 123 456', '09 123 999']);
  });

  test('matches name case-insensitively and requires three characters', () {
    final history = [parcel('Ma Su', '09123456', 1)];
    expect(receiverSuggestions(history, 'ma ', byPhone: false), isEmpty);
    expect(
      receiverSuggestions(history, 'MA S', byPhone: false).single.name,
      'Ma Su',
    );
  });

  test('limits suggestions to five', () {
    final history = List.generate(
      8,
      (i) => parcel('Receiver $i', '0912345$i', i + 1),
    );
    expect(
      receiverSuggestions(history, 'Receiver', byPhone: false),
      hasLength(5),
    );
  });
}
