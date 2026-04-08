import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/features/led_controller/domain/models/led_controller_state.dart';

void main() {
  group('LedControllerState', () {
    test('default state has correct values', () {
      const state = LedControllerState();
      expect(state.hue, 0.0);
      expect(state.saturation, 0.0);
      expect(state.brightness, 1.0);
      expect(state.activeEffect, isNull);
      expect(state.isPowerOn, true);
    });

    test('default color is white', () {
      const state = LedControllerState();
      expect(state.color, const Color(0xFFFFFFFF));
    });

    test('default hexCode is #FFFFFF', () {
      const state = LedControllerState();
      expect(state.hexCode, '#FFFFFF');
    });

    test('copyWith(hue: 120.0) changes hue, keeps other fields', () {
      const state = LedControllerState();
      final updated = state.copyWith(hue: 120.0);
      expect(updated.hue, 120.0);
      expect(updated.saturation, 0.0);
      expect(updated.brightness, 1.0);
      expect(updated.activeEffect, isNull);
      expect(updated.isPowerOn, true);
    });

    test('copyWith(activeEffect: () => rainbow) sets effect to rainbow', () {
      const state = LedControllerState();
      final updated = state.copyWith(activeEffect: () => 'rainbow');
      expect(updated.activeEffect, 'rainbow');
    });

    test('copyWith(activeEffect: () => null) sets effect to null', () {
      const state = LedControllerState(activeEffect: 'pulse');
      final updated = state.copyWith(activeEffect: () => null);
      expect(updated.activeEffect, isNull);
    });

    test('HSV(0, 1.0, 1.0) produces red: hexCode == #FF0000', () {
      const state = LedControllerState(hue: 0.0, saturation: 1.0, brightness: 1.0);
      expect(state.hexCode, '#FF0000');
    });

    test('HSV(120, 1.0, 1.0) produces green: hexCode == #00FF00', () {
      const state = LedControllerState(hue: 120.0, saturation: 1.0, brightness: 1.0);
      expect(state.hexCode, '#00FF00');
    });

    test('HSV(240, 1.0, 1.0) produces blue: hexCode == #0000FF', () {
      const state = LedControllerState(hue: 240.0, saturation: 1.0, brightness: 1.0);
      expect(state.hexCode, '#0000FF');
    });

    test('brightness=0.0 produces black: hexCode == #000000', () {
      const state = LedControllerState(brightness: 0.0);
      expect(state.hexCode, '#000000');
    });

    test('hexCode is always uppercase with # prefix', () {
      const state = LedControllerState(hue: 30.0, saturation: 0.5, brightness: 0.8);
      final hex = state.hexCode;
      expect(hex.startsWith('#'), true);
      expect(hex.length, 7);
      expect(hex, hex.toUpperCase());
    });
  });
}
