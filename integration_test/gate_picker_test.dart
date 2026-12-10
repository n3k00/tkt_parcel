import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tkt_parcel/features/auth/providers/auth_provider.dart';
import 'package:tkt_parcel/features/gate/data/models/gate_models.dart';
import 'package:tkt_parcel/features/gate/presentation/screens/gate_incoming_screen.dart';
import 'package:tkt_parcel/features/gate/presentation/screens/gate_ledger_screen.dart';
import 'package:tkt_parcel/features/gate/presentation/widgets/gate_assigned_driver_picker.dart';
import 'package:tkt_parcel/features/gate/providers/gate_providers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final ledger in [true, false]) {
    testWidgets(
      '${ledger ? 'Gate Ledger' : 'Gate Incoming'} excludes unassigned driver',
      (tester) async {
        const assigned = GateDriver(
          id: 'assigned',
          name: 'Assigned Driver',
          phone: '',
          vehicleNo: '1E-1167',
        );
        final unassigned = GateDriver.fromMap({
          'id': 'unassigned',
          'name': 'Unassigned Driver',
          'phone': '',
          'vehicle_no': null,
        });
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              staffProfileProvider.overrideWith((ref) async => null),
              gateLedgersProvider.overrideWith((ref) async => []),
              gateIncomingListsProvider.overrideWith((ref) async => []),
              gateDriversProvider.overrideWith(
                (ref) async => [assigned, unassigned],
              ),
              gateAssignedDriversProvider.overrideWith(
                (ref) async => [assigned],
              ),
            ],
            child: MaterialApp(
              home: ledger
                  ? const GateLedgerScreen()
                  : const GateIncomingScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(ledger ? 'New Ledger' : 'New Incoming'));
        await tester.pumpAndSettle();
        expect(find.byType(SimpleDialog), findsOneWidget);
        expect(find.textContaining('Unassigned Driver'), findsNothing);
        expect(find.textContaining('1E-1167'), findsOneWidget);
        expect(find.byType(SimpleDialogOption), findsOneWidget);
        Navigator.of(tester.element(find.byType(SimpleDialog))).pop();
        await tester.pumpAndSettle();
      },
    );
  }
}
