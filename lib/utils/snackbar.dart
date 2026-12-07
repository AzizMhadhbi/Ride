import 'package:material_ui/material_ui.dart';

/// Shows one SnackBar and replaces any already visible one, so rapid gestures
/// never stack messages on top of each other.
///
/// Free function instead of a screen method because several screens need it
/// (the board, the saved list, ...). [actionLabel] and [onAction] travel
/// together: SnackBarAction requires a non-null callback, so a label without
/// a callback simply renders a plain SnackBar.
void showSnack(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      action: actionLabel == null || onAction == null
          ? null
          : SnackBarAction(label: actionLabel, onPressed: onAction),
    ),
  );
}
