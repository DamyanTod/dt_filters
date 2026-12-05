import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/dt_filters_widgets.dart';

/// Shown when there are no categories.
///
/// Extend it with a [DTFiltersEmptyViewState] subclass to change its look,
/// see [DTFiltersEmptyViewFactory].
class DTFiltersEmptyView extends StatefulWidget {
  const DTFiltersEmptyView({super.key, this.onReload});

  /// Called by the reload button, the icon spins until it completes.
  /// The button is hidden when null.
  final Future<void> Function()? onReload;

  @override
  State<DTFiltersEmptyView> createState() => DTFiltersEmptyViewState();
}

class DTFiltersEmptyViewState extends State<DTFiltersEmptyView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  /// Spins while [reload] runs.
  @protected
  Animation<double> get reloadAnimation => _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
  }

  /// Calls [DTFiltersEmptyView.onReload] unless it is already running.
  @protected
  Future<void> reload() async {
    final onReload = widget.onReload;
    if (onReload == null || _controller.isAnimating) return;

    _controller.repeat();
    try {
      await onReload();
    } finally {
      if (mounted) _controller.reset();
    }
  }

  Widget _rotate(Widget widget) => AnimatedBuilder(
    animation: _controller,
    child: widget,
    builder: (BuildContext context, Widget? child) => Transform.rotate(
      angle: _controller.value * 2.0 * math.pi,
      child: child,
    ),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = DTFiltersLocalizations.of(context);
    return SafeArea(
      child: Center(
        child: TextButton(
          child: Padding(
            padding: .all(8),
            child: Column(
              mainAxisSize: .min,
              mainAxisAlignment: .center,
              spacing: 16,
              children: <Widget>[
                Text(
                  localizations.noResultsFound,
                  textAlign: .center,
                  style: TextStyle(
                    fontWeight: .w700,
                    fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                  ),
                ),
                Column(
                  mainAxisSize: .min,
                  children: <Widget>[
                    Text(
                      localizations.pleaseTryAgain,
                      textAlign: .center,
                      style: TextStyle(
                        fontSize: Theme.of(
                          context,
                        ).textTheme.titleMedium?.fontSize,
                      ),
                    ),
                    if (widget.onReload != null)
                      _rotate(Icon(Icons.refresh, size: 44)),
                  ],
                ),
              ],
            ),
          ),
          onPressed: widget.onReload == null ? null : reload,
        ),
      ),
    );
  }
}
