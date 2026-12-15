import 'dart:async';

import 'package:flutter/material.dart';
import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/category/dt_filter_values.dart';
import 'package:dt_filters/src/dt_filters_widgets.dart';

/// Returns the number of results for the filters stored in [category].
typedef DTFiltersResultsCountCallback =
    Future<int> Function(DTFilterCategory category);

/// Search button of a [DTFilterCategory].
///
/// Shows [DTFiltersLocalizations.search] by default. With [resultsCount] it asks
/// for the number of results on every filter change and shows
/// [DTFiltersLocalizations.searchWithResults].
///
/// Extend it with a [DTFiltersSearchButtonState] subclass to change its look,
/// see [DTFiltersSearchButtonFactory].
class DTFiltersSearchButton extends StatefulWidget {
  const DTFiltersSearchButton({
    super.key,
    required this.category,
    required this.localizations,
    required this.onPressed,
    this.resultsCount,
    this.debounce = Duration.zero,
  });

  /// Stored category holding the selected values.
  final DTFilterCategory category;
  final DTFiltersLocalizations localizations;
  final VoidCallback onPressed;
  final DTFiltersResultsCountCallback? resultsCount;

  /// Wait after the last change before calling [resultsCount].
  final Duration debounce;

  @override
  State<DTFiltersSearchButton> createState() => DTFiltersSearchButtonState();
}

class DTFiltersSearchButtonState extends State<DTFiltersSearchButton> {
  Timer? _debounceTimer;
  DTFilterValues _requestedValues = const DTFilterValues();
  int _requestId = 0;
  int? _count;
  bool _isLoading = false;

  /// Last received number of results, null until it arrives or on failure.
  @protected
  int? get count => _count;

  /// Whether a number of results is being requested.
  @protected
  bool get isLoading => _isLoading;

  /// Text of the button for the current [count].
  @protected
  String get label => switch (count) {
    final count? => widget.localizations.searchWithResults(count),
    null => widget.localizations.search,
  };

  @override
  void initState() {
    super.initState();
    _requestedValues = widget.category.values;
    _fetchCount(debounce: Duration.zero);
  }

  /// Requests a new count when the category or its values change, or when
  /// [DTFiltersSearchButton.resultsCount] is added or removed. A new callback
  /// alone doesn't, so an inline closure rebuilt by the parent is fine.
  @override
  void didUpdateWidget(DTFiltersSearchButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    final values = widget.category.values;
    if (oldWidget.category != widget.category ||
        (oldWidget.resultsCount == null) != (widget.resultsCount == null) ||
        values != _requestedValues) {
      _requestedValues = values;
      _fetchCount(debounce: widget.debounce);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  /// Called before [build] only, so it updates the fields without setState.
  void _fetchCount({required Duration debounce}) {
    _debounceTimer?.cancel();
    // Ignores answers of previous requests.
    final requestId = ++_requestId;
    if (widget.resultsCount == null) {
      _count = null;
      _isLoading = false;
      return;
    }
    _isLoading = true;

    Future<void> request() async {
      // The latest callback, the parent may have rebuilt it meanwhile.
      final resultsCount = widget.resultsCount;
      int? count;
      try {
        count = await resultsCount?.call(widget.category);
      } catch (_) {
        count = null;
      }
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _count = count;
        _isLoading = false;
      });
    }

    if (debounce == Duration.zero) {
      request();
    } else {
      _debounceTimer = Timer(debounce, request);
    }
  }

  @override
  Widget build(BuildContext context) => DTFiltersWidgets.button(
    textLabel: label,
    isLoading: isLoading,
    onPressed: widget.onPressed,
  );
}
