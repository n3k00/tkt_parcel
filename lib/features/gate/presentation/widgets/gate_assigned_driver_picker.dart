import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/gate_models.dart';
import '../../providers/gate_providers.dart';

final gateAssignedDriversProvider =
    FutureProvider.autoDispose<List<GateDriver>>(
      (ref) => ref.watch(gateRepositoryProvider).fetchAssignedDrivers(),
    );

Future<GateDriver?> showGateAssignedDriverPicker(
  BuildContext context,
) => showDialog<GateDriver>(
  context: context,
  builder: (context) => Consumer(
    builder: (context, ref, _) => SimpleDialog(
      title: const Text('Select Driver'),
      children: ref
          .watch(gateAssignedDriversProvider)
          .when(
            loading: () => const [Center(child: CircularProgressIndicator())],
            error: (_, _) => [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text('Assigned vehicles are unavailable. Try again.'),
              ),
              SimpleDialogOption(
                onPressed: () => ref.invalidate(gateAssignedDriversProvider),
                child: const Text('Retry'),
              ),
            ],
            data: (drivers) => drivers.isEmpty
                ? const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'No active vehicles with an assigned driver.',
                      ),
                    ),
                  ]
                : [
                    for (final driver in drivers)
                      SimpleDialogOption(
                        onPressed: () => Navigator.pop(context, driver),
                        child: Text('${driver.name}  |  ${driver.vehicleNo}'),
                      ),
                  ],
          ),
    ),
  ),
);
