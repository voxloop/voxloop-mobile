import 'package:flutter/material.dart';

/// A confirmation dialog for removing a device.
///
/// Shows the device name in the confirmation text and offers Cancel
/// (returns `false`) and Entfernen (returns `true`) buttons. The
/// "Entfernen" button uses destructive styling with the error color.
class RemoveDialog extends StatelessWidget {
  const RemoveDialog({super.key, required this.deviceName});

  /// The name of the device to be removed, displayed in the dialog body.
  final String deviceName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      label: 'Bestätigungsdialog: Gerät entfernen',
      child: AlertDialog(
        title: Text(
          'Gerät entfernen',
          style: theme.textTheme.headlineMedium,
        ),
        content: Text(
          "Möchtest du '$deviceName' wirklich entfernen?",
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Entfernen'),
          ),
        ],
      ),
    );
  }
}
