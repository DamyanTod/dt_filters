import 'package:flutter/material.dart';

const screenPadding = 20.0;
const edgeInsetsScreenPadding = EdgeInsets.only(
  left: screenPadding,
  right: screenPadding,
);

/// Style of the filter titles, muted by the theme so it fits dark mode too.
TextStyle filtersGreyStyle(BuildContext context) => TextStyle(
  color: Theme.of(context).colorScheme.onSurfaceVariant,
  fontSize: 12,
);
