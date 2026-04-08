import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import 'package:voxloop_mobile/core/ble/models/device.dart';
import 'project_type_icon.dart';

/// A card displaying a scan result device with a connect button.
///
/// Shows the device name, project type, and a trailing button that
/// transitions through 4 states:
/// - **Offline:** disabled button showing "Offline" text
/// - **Ready:** enabled "Verbinden" button
/// - **Connecting:** disabled button with [CircularProgressIndicator]
/// - **Connected:** disabled button with checkmark icon, then pops back
///
/// Checks [mounted] before [setState] calls to prevent
/// setState-after-dispose errors.
class ScanResultCard extends StatefulWidget {
  const ScanResultCard({
    super.key,
    required this.device,
    required this.onConnect,
  });

  /// The scan result device to display.
  final Device device;

  /// Called when the device connection completes, before navigating back.
  final Future<void> Function(Device device) onConnect;

  @override
  State<ScanResultCard> createState() => _ScanResultCardState();
}

class _ScanResultCardState extends State<ScanResultCard> {
  bool _isConnecting = false;
  bool _isConnected = false;

  Future<void> _handleConnect() async {
    setState(() {
      _isConnecting = true;
    });

    try {
      await widget.onConnect(widget.device);

      if (!mounted) {
        return;
      }

      setState(() {
        _isConnecting = false;
        _isConnected = true;
      });

      await Future<void>.delayed(const Duration(milliseconds: 500));

      if (!mounted) {
        return;
      }

      context.pop();
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isConnecting = false;
        _isConnected = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Die BLE-Verbindung konnte nicht hergestellt werden.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      label:
          '${widget.device.name}, '
          '${Device.projectTypeLabel(widget.device.projectType)}, '
          '${widget.device.isOnline ? "Online" : "Offline"}',
      child: Card(
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: BorderSide(color: colorScheme.outline, width: 1),
        ),
        child: ListTile(
          leading: ProjectTypeIcon(projectType: widget.device.projectType),
          title: Text(
            widget.device.name,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          subtitle: Text(
            Device.projectTypeLabel(widget.device.projectType),
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          trailing: _buildTrailingButton(),
        ),
      ),
    );
  }

  Widget _buildTrailingButton() {
    if (!widget.device.isOnline) {
      return FilledButton.tonal(onPressed: null, child: const Text('Offline'));
    }

    if (_isConnecting) {
      return FilledButton.tonal(
        onPressed: null,
        child: const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (_isConnected) {
      return FilledButton.tonal(
        onPressed: null,
        child: const Icon(Icons.check, size: 20),
      );
    }

    return FilledButton.tonal(
      onPressed: _handleConnect,
      child: const Text('Verbinden'),
    );
  }
}
