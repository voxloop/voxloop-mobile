import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/models/wifi_network.dart';

/// Selectable WLAN row with security and signal strength metadata.
class WifiNetworkTile extends StatelessWidget {
  const WifiNetworkTile({
    super.key,
    required this.network,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final WifiNetwork network;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${network.ssid}, ${network.secured ? "gesichert" : "offen"}, '
          'Signal ${network.signalLevel} von 4',
      child: Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        color: selected
            ? colorScheme.secondaryContainer
            : colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: BorderSide(
            color: selected ? colorScheme.primary : colorScheme.outline,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: enabled ? onTap : null,
          child: ListTile(
            leading: Icon(
              _signalIcon(network.signalLevel),
              color: colorScheme.primary,
            ),
            title: Text(network.ssid),
            subtitle: Row(
              children: [
                Icon(
                  network.secured ? Icons.lock : Icons.lock_open,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  network.secured ? 'Gesichert' : 'Offen',
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text('${network.rssi} dBm', style: theme.textTheme.labelMedium),
              ],
            ),
            trailing: Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: selected
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  IconData _signalIcon(int level) {
    switch (level) {
      case 4:
        return Icons.wifi;
      case 3:
        return Icons.network_wifi_3_bar;
      case 2:
        return Icons.network_wifi_2_bar;
      default:
        return Icons.network_wifi_1_bar;
    }
  }
}
