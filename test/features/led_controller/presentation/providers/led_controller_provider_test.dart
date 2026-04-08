import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:typed_data';
import 'package:voxloop_mobile/core/ble/ble_scan_provider.dart';
import 'package:voxloop_mobile/core/ble/mock_ble_adapter.dart';
import 'package:voxloop_mobile/core/ble/models/gatt_characteristics.dart';
import 'package:voxloop_mobile/core/ble/models/protocol_frame.dart';
import 'package:voxloop_mobile/features/device_control/presentation/providers/current_control_device_provider.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/providers/led_controller_provider.dart';

void main() {
  group('LedControllerNotifier', () {
    test('initial state matches LedControllerState defaults', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final state = container.read(ledControllerProvider);
      expect(state.hue, 0.0);
      expect(state.saturation, 0.0);
      expect(state.brightness, 1.0);
      expect(state.activeEffect, isNull);
      expect(state.isPowerOn, true);
    });

    test('setHueSaturation(180.0, 0.5) updates hue and saturation', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container
          .read(ledControllerProvider.notifier)
          .setHueSaturation(180.0, 0.5);
      final state = container.read(ledControllerProvider);
      expect(state.hue, 180.0);
      expect(state.saturation, 0.5);
    });

    test('setBrightness(0.75) updates brightness only', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(ledControllerProvider.notifier).setBrightness(0.75);
      final state = container.read(ledControllerProvider);
      expect(state.brightness, 0.75);
      expect(state.hue, 0.0);
      expect(state.saturation, 0.0);
    });

    test('setEffect(pulse) sets activeEffect to pulse', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(ledControllerProvider.notifier).setEffect('pulse');
      final state = container.read(ledControllerProvider);
      expect(state.activeEffect, 'pulse');
    });

    test('setEffect(null) clears activeEffect', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(ledControllerProvider.notifier).setEffect('rainbow');
      container.read(ledControllerProvider.notifier).setEffect(null);
      final state = container.read(ledControllerProvider);
      expect(state.activeEffect, isNull);
    });

    test('togglePower flips isPowerOn from true to false', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(ledControllerProvider.notifier).togglePower();
      final state = container.read(ledControllerProvider);
      expect(state.isPowerOn, false);
    });

    test('togglePower twice returns to original power state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(ledControllerProvider.notifier).togglePower();
      container.read(ledControllerProvider.notifier).togglePower();
      final state = container.read(ledControllerProvider);
      expect(state.isPowerOn, true);
    });

    test('setHueSaturation preserves brightness and effect', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(ledControllerProvider.notifier).setBrightness(0.5);
      container.read(ledControllerProvider.notifier).setEffect('rainbow');
      container
          .read(ledControllerProvider.notifier)
          .setHueSaturation(90.0, 0.8);
      final state = container.read(ledControllerProvider);
      expect(state.hue, 90.0);
      expect(state.saturation, 0.8);
      expect(state.brightness, 0.5);
      expect(state.activeEffect, 'rainbow');
    });

    test(
      'dispatches BLE control command when a control device is active',
      () async {
        final adapter = _RecordingBleAdapter();
        final container = ProviderContainer(
          overrides: [
            bleAdapterProvider.overrideWithValue(adapter),
            currentControlDeviceIdProvider.overrideWithValue('stub-001'),
          ],
        );
        addTearDown(container.dispose);

        container.read(ledControllerProvider.notifier).setBrightness(0.75);
        await Future<void>.delayed(Duration.zero);

        expect(adapter.writes, hasLength(1));
        final write = adapter.writes.single;
        expect(write.deviceId, 'stub-001');
        expect(write.characteristic, GattCharacteristics.control);

        final frame = ProtocolFrame.decode(Uint8List.fromList(write.data));
        expect(frame, isNotNull);
        expect(frame!.type, MessageType.controlCommand);
      },
    );
  });
}

class _RecordingBleAdapter extends MockBleAdapter {
  final List<_BleWriteCall> writes = [];

  @override
  Future<void> writeCharacteristic(
    String deviceId,
    String charUuid,
    List<int> data, {
    bool withResponse = false,
  }) async {
    writes.add(
      _BleWriteCall(
        deviceId: deviceId,
        characteristic: charUuid,
        data: List<int>.from(data),
      ),
    );
    await super.writeCharacteristic(
      deviceId,
      charUuid,
      data,
      withResponse: withResponse,
    );
  }
}

class _BleWriteCall {
  const _BleWriteCall({
    required this.deviceId,
    required this.characteristic,
    required this.data,
  });

  final String deviceId;
  final String characteristic;
  final List<int> data;
}
