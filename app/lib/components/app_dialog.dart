import 'package:flutter/material.dart';

class AppDialog extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget> actions;

  const AppDialog({super.key, required this.title, required this.child, this.actions = const []});

  static Future<T?> show<T>(BuildContext context, {required String title, required Widget child, List<Widget> actions = const []}) {
    return showDialog<T>(
      context: context,
      builder: (ctx) => AppDialog(title: title, child: child, actions: actions),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: child,
      actions: actions,
    );
  }
}
