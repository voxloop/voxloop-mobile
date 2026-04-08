import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/core/ble/ble_connection_provider.dart';
import 'package:voxloop_mobile/core/ble/ble_scan_provider.dart';
import 'package:voxloop_mobile/core/ble/mock_ble_adapter.dart';
import 'package:voxloop_mobile/core/ble/models/ble_connection_state.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [bleAdapterProvider.overrideWithValue(MockBleAdapter())],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('BleConnectionNotifier', () {
    test('initial state is disconnected', () {
      final state = container.read(bleConnectionProvider);
      expect(state, BleConnectionState.disconnected);
    });

    test('connect transitions to connected', () async {
      final notifier = container.read(bleConnectionProvider.notifier);
      await notifier.connect('stub-001');

      final state = container.read(bleConnectionProvider);
      expect(state, BleConnectionState.connected);
    });

    test('disconnect transitions to disconnected', () async {
      final notifier = container.read(bleConnectionProvider.notifier);
      await notifier.connect('stub-001');
      await notifier.disconnect();

      final state = container.read(bleConnectionProvider);
      expect(state, BleConnectionState.disconnected);
    });

    test('connect sets connectedDeviceId', () async {
      final notifier = container.read(bleConnectionProvider.notifier);
      await notifier.connect('stub-001');

      expect(notifier.connectedDeviceId, 'stub-001');
    });

    test('disconnect clears connectedDeviceId', () async {
      final notifier = container.read(bleConnectionProvider.notifier);
      await notifier.connect('stub-001');
      await notifier.disconnect();

      expect(notifier.connectedDeviceId, isNull);
    });

    test('connecting state is intermediate', () async {
      final states = <BleConnectionState>[];
      container.listen(bleConnectionProvider, (previous, next) {
        states.add(next);
      }, fireImmediately: false);

      final notifier = container.read(bleConnectionProvider.notifier);
      await notifier.connect('stub-001');

      // Should have gone through connecting -> connected
      expect(states, contains(BleConnectionState.connecting));
      expect(states, contains(BleConnectionState.connected));

      // connecting must appear before connected
      final connectingIndex = states.indexOf(BleConnectionState.connecting);
      final connectedIndex = states.indexOf(BleConnectionState.connected);
      expect(connectingIndex, lessThan(connectedIndex));
    });

    test('disconnect when not connected is no-op', () async {
      final notifier = container.read(bleConnectionProvider.notifier);
      // Should not throw
      await notifier.disconnect();

      final state = container.read(bleConnectionProvider);
      expect(state, BleConnectionState.disconnected);
    });

    test('can connect to different devices sequentially', () async {
      final notifier = container.read(bleConnectionProvider.notifier);

      await notifier.connect('stub-001');
      expect(notifier.connectedDeviceId, 'stub-001');

      await notifier.disconnect();
      expect(notifier.connectedDeviceId, isNull);

      await notifier.connect('stub-002');
      expect(notifier.connectedDeviceId, 'stub-002');
    });

    test(
      'keeps earlier device connected when switching to another device',
      () async {
        final notifier = container.read(bleConnectionProvider.notifier);

        await notifier.connect('stub-001');
        await notifier.connect('stub-002');

        expect(notifier.connectedDeviceId, 'stub-002');
        expect(
          notifier.connectedDeviceIds,
          containsAll(['stub-001', 'stub-002']),
        );
      },
    );

    test('connect on already connected device only activates it', () async {
      final notifier = container.read(bleConnectionProvider.notifier);

      await notifier.connect('stub-001');
      await notifier.connect('stub-002');
      await notifier.connect('stub-001');

      expect(notifier.connectedDeviceId, 'stub-001');
      expect(notifier.connectedDeviceIds.length, 2);
    });

    test('disconnecting state appears during disconnect', () async {
      final states = <BleConnectionState>[];

      final notifier = container.read(bleConnectionProvider.notifier);
      await notifier.connect('stub-001');

      // Now listen for disconnect states
      container.listen(bleConnectionProvider, (previous, next) {
        states.add(next);
      }, fireImmediately: false);

      await notifier.disconnect();

      expect(states, contains(BleConnectionState.disconnecting));
      expect(states, contains(BleConnectionState.disconnected));
    });
  });
}
