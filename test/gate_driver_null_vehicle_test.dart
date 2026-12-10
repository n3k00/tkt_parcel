import 'package:flutter_test/flutter_test.dart';
import 'package:tkt_parcel/features/gate/data/models/gate_models.dart';

void main() {
  test('gate driver without vehicle_no remains readable', () {
    final driver = GateDriver.fromMap({
      'id': 'driver-id',
      'name': 'Driver One',
      'phone': '09123456789',
      'vehicle_no': null,
    });

    expect(driver.vehicleNo, '—');
  });
}
