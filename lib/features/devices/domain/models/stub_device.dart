// Backward compatibility: re-exports Device as StubDevice.
// All new code should import Device directly from lib/core/ble/models/device.dart.
import 'package:voxloop_mobile/core/ble/models/device.dart';

export 'package:voxloop_mobile/core/ble/models/device.dart' show Device;

/// @deprecated Use [Device] from lib/core/ble/models/device.dart instead.
typedef StubDevice = Device;
