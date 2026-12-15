import 'package:flutter/material.dart';
import 'package:dt_filters/src/dt_filters_widgets.dart';

enum DTFiltersButtonType { primary, tertiary }

/// Button of the filters screen.
///
/// Extend it to change its look, see [DTFiltersButtonFactory].
class DTFiltersButton extends StatelessWidget {
  const DTFiltersButton({
    super.key,
    required this.textLabel,
    required this.onPressed,
    this.type = .primary,
    this.isLoading = false,
  });

  final String textLabel;
  final VoidCallback onPressed;
  final DTFiltersButtonType type;

  /// Shows a progress indicator next to [textLabel].
  final bool isLoading;

  Color _backgroundColor(BuildContext context) => switch (type) {
    .primary => Theme.of(context).colorScheme.primary,
    .tertiary => Theme.of(context).colorScheme.onSurface,
  };

  Color _foregroundColor(BuildContext context) => switch (type) {
    .primary => Theme.of(context).colorScheme.onPrimary,
    .tertiary => Theme.of(context).colorScheme.surface,
  };

  @override
  Widget build(BuildContext context) => Container(
    color: _backgroundColor(context),
    constraints: const BoxConstraints(minHeight: 40),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: _foregroundColor(context)),
      child: Center(
        child: isLoading
            ? Row(
                mainAxisSize: .min,
                spacing: 8,
                children: [
                  Text(textLabel),
                  SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _foregroundColor(context),
                    ),
                  ),
                ],
              )
            : Text(textLabel),
      ),
    ),
  );
}
