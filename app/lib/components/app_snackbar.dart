import 'package:flutter/material.dart';

class AppSnackbar {
  static void show(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
    final bar = SnackBar(
      content: Text(message),
      action: (actionLabel != null && onAction != null)
          ? SnackBarAction(label: actionLabel, onPressed: onAction)
          : null,
      behavior: SnackBarBehavior.floating,
    );
    ScaffoldMessenger.of(context).showSnackBar(bar);
  }
}
