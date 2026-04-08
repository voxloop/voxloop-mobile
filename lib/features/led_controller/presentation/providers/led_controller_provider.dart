import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../device_control/presentation/providers/current_control_device_provider.dart';
import '../../../../core/transport/transport_connection_provider.dart';
import '../../data/led_control_command_codec.dart';
import '../../domain/models/led_controller_state.dart';

/// Riverpod provider for the LED controller state.
///
/// Manages an [LedControllerState] instance with methods for updating
/// hue/saturation, brightness, active effect, and power state. Follows
/// the same [NotifierProvider] pattern as [DeviceListNotifier].
final ledControllerProvider =
    NotifierProvider<LedControllerNotifier, LedControllerState>(
      LedControllerNotifier.new,
    );

/// Notifier that manages the LED controller state.
///
/// All mutations create a new [LedControllerState] via [copyWith] so
/// Riverpod correctly detects changes and rebuilds dependent widgets.
class LedControllerNotifier extends Notifier<LedControllerState> {
  @override
  LedControllerState build() => const LedControllerState();

  /// Updates hue and saturation from color wheel interaction.
  void setHueSaturation(double hue, double saturation) {
    state = state.copyWith(hue: hue, saturation: saturation);
    _dispatchControlCommand();
  }

  /// Updates brightness from slider interaction.
  void setBrightness(double brightness) {
    state = state.copyWith(brightness: brightness);
    _dispatchControlCommand();
  }

  /// Sets the active effect, or null to deactivate all effects.
  void setEffect(String? effect) {
    state = state.copyWith(activeEffect: () => effect);
    _dispatchControlCommand();
  }

  /// Toggles the power state between on and off.
  void togglePower() {
    state = state.copyWith(isPowerOn: !state.isPowerOn);
    _dispatchControlCommand();
  }

  void _dispatchControlCommand() {
    final deviceId = ref.read(currentControlDeviceIdProvider);
    if (deviceId == null) {
      return;
    }

    final payload = LedControlCommandCodec.encode(state);
    unawaited(
      ref
          .read(transportConnectionProvider.notifier)
          .sendControl(deviceId, payload),
    );
  }
}
