import 'package:flutter/material.dart';

Future<void> showErrorDialog(
  BuildContext context, {
  String title = 'Error',
  required String message,
  String primaryLabel = 'OK',
  String? secondaryLabel,
  VoidCallback? onSecondary,
}) {
  return showDialog<void>(
    context: context,
    builder: (dContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dContext).pop(),
          child: Text(primaryLabel),
        ),
        if (secondaryLabel != null)
          TextButton(
            onPressed: () {
              Navigator.of(dContext).pop();
              try {
                onSecondary?.call();
              } catch (_) {}
            },
            child: Text(secondaryLabel),
          ),
      ],
    ),
  );
}