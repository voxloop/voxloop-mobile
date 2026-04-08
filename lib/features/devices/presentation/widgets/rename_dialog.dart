import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// A dialog for renaming a device.
///
/// Shows a [TextField] pre-filled with [currentName] and Save/Cancel
/// buttons. Returns the new name as a [String] if the user confirms,
/// or `null` if cancelled. The "Namen speichern" button is disabled
/// when the text field is empty.
class RenameDialog extends StatefulWidget {
  const RenameDialog({super.key, required this.currentName});

  /// The current device name, used to pre-fill the text field.
  final String currentName;

  @override
  State<RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<RenameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(
        'Gerät umbenennen',
        style: theme.textTheme.headlineMedium,
      ),
      content: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _controller,
        builder: (context, value, child) {
          return TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 30,
            maxLines: 1,
            style: theme.textTheme.bodyMedium,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
            ),
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Abbrechen'),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, child) {
            final isEmpty = value.text.trim().isEmpty;
            return FilledButton(
              onPressed: isEmpty
                  ? null
                  : () =>
                      Navigator.of(context).pop(_controller.text.trim()),
              child: const Text('Namen speichern'),
            );
          },
        ),
      ],
    );
  }
}
