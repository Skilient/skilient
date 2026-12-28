import 'package:flutter/material.dart';
import 'package:skilient/core/api/api_failure.dart';
import 'package:skilient/core/theme/theme.dart';

/// A short message at the bottom, with at most one action.
void showSkToast(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: actionLabel == null ? 4 : 7),
        // One with an action would otherwise stay until it is swiped away.
        persist: false,
        action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
}

/// Says why something didn't work.
void showSkFailure(BuildContext context, Object error, {VoidCallback? onRetry}) {
  final failure = ApiFailure.from(error);
  showSkToast(context, failure.message, actionLabel: failure.canRetry && onRetry != null ? 'Try again' : null, onAction: onRetry);
}

/// A bottom sheet with a title; it grows with its content and stays above the keyboard.
Future<T?> showSkSheet<T>(BuildContext context, {required String title, required WidgetBuilder builder}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Padding(
    padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: context.skText.h3)),
          const SizedBox(height: 14),
          builder(context),
        ],
      ),
    ),
  ),
);

/// Asks before something that can't be undone. True when they confirmed.
Future<bool> confirmSk(BuildContext context, {required String title, required String message, required String confirmLabel, bool destructive = false}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: context.skText.h3),
        content: Text(message, style: context.skText.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: destructive ? TextButton.styleFrom(foregroundColor: context.sk.textError) : null,
            child: Text(confirmLabel),
          ),
        ],
      ),
    ) ??
    false;
