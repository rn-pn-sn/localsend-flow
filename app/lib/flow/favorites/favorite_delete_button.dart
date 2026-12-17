import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';

/// Removes a favorite. Red on every theme, and as wide as the dialog.
class FavoriteDeleteButton extends StatelessWidget {
  final VoidCallback onPressed;

  const FavoriteDeleteButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Colors.red,
        minimumSize: const Size(double.infinity, 40),
        alignment: Alignment.center,
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.delete, color: Colors.red),
      label: Text(t.general.delete),
    );
  }
}
