import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tkt_parcel/features/gate/data/models/gate_models.dart';
import 'package:tkt_parcel/features/gate/presentation/widgets/gate_assigned_driver_picker.dart';
import 'package:tkt_parcel/features/gate/providers/gate_providers.dart';

void main() {
  testWidgets('ledger and incoming shared picker excludes unassigned driver', (
    tester,
  ) async {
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
    GateDriver? selected;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gateDriversProvider.overrideWith(
            (ref) async => [assigned, unassigned],
          ),
          gateAssignedDriversProvider.overrideWith((ref) async => [assigned]),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  selected = await showGateAssignedDriverPicker(context);
                },
                child: const Text('Open picker'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Unassigned Driver'), findsNothing);
    await tester.tap(find.textContaining('1E-1167'));
    await tester.pumpAndSettle();
    expect(selected?.id, assigned.id);
    expect(unassigned.vehicleNo, '—');
  });
}
