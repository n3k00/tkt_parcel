import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:tkt_parcel/data/local/database/app_database.dart';
import 'package:tkt_parcel/data/models/enums/payment_status.dart';
import 'package:tkt_parcel/data/models/parcel.dart';
import 'package:tkt_parcel/data/repositories/parcel_repository.dart';
import 'package:tkt_parcel/features/auth/data/models/staff_profile.dart';
import 'package:tkt_parcel/features/auth/providers/auth_provider.dart';
import 'package:tkt_parcel/features/parcel/presentation/providers/parcel_form_provider.dart';
import 'package:tkt_parcel/features/parcel/presentation/widgets/receiver_fields.dart';
import 'package:tkt_parcel/providers/parcel_repository_provider.dart';

class _TestFormNotifier extends ParcelFormNotifier {
  @override
  Future<ParcelFormState> build() async => const ParcelFormState(
    sourceTownOptions: [],
    destinationTownOptions: [],
    fromTown: '',
    toTown: '',
  );
}

void main() {
  testWidgets('selecting a receiver fills name and phone', (tester) async {
    final previous = ParcelModel.create(
      trackingId: 'TGI-260101-0001',
      fromTown: 'Taunggyi',
      toTown: 'Lashio',
      cityCode: 'TGI',
      accountCode: '',
      senderName: 'Sender',
      senderPhone: '09111111111',
      receiverName: 'Ma Su',
      receiverPhone: '09123456789',
      parcelType: 'Box',
      numberOfParcels: 1,
      totalCharges: 0,
      paymentStatus: PaymentStatus.unpaid,
    );
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = ParcelRepository(database.parcelsDao);
    await repository.createParcel(previous);
    final container = ProviderContainer(
      overrides: [
        parcelFormProvider.overrideWith(_TestFormNotifier.new),
        parcelRepositoryProvider.overrideWithValue(repository),
        staffProfileProvider.overrideWith(
          (ref) async => const StaffProfile(
            userId: 'staff_tgi',
            role: 'staff',
            isActive: true,
            branchId: 'source_tgi',
            branchCityCode: 'TGI',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(parcelFormProvider.future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: ReceiverFields(
              form: container.read(parcelFormProvider).requireValue,
              accountId: 'staff_tgi',
            ),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, 'Ma S');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('09123456789'));
    await tester.pump();

    final fields = tester
        .widgetList<TextFormField>(find.byType(TextFormField))
        .toList();
    expect(fields[0].controller!.text, 'Ma Su');
    expect(fields[1].controller!.text, '09123456789');
    expect(
      container.read(parcelFormProvider).requireValue.receiverPhone,
      '09123456789',
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: ReceiverFields(
              form: container.read(parcelFormProvider).requireValue,
              accountId: 'staff_lso',
            ),
          ),
        ),
      ),
    );
    final switchedFields = tester
        .widgetList<TextFormField>(find.byType(TextFormField))
        .toList();
    expect(switchedFields[0].controller!.text, isEmpty);
    expect(switchedFields[1].controller!.text, isEmpty);
  });
}
