import 'package:flutter/material.dart';
import 'package:dt_filters/src/constants/dt_styles.dart';
import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/dt_filters_widgets.dart';
import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';

/// Range slider of a [DTFilterRangeType]. Values are read from the store on
/// every build, the filters screen rebuilds whenever the store changes.
///
/// Extend it to change its look, see [DTRangeSliderFieldFactory].
class DTRangeSliderField extends StatelessWidget {
  const DTRangeSliderField({
    super.key,
    required this.sliderType,
    required this.category,
  });

  final DTFilterCategory category;
  final DTFilterRangeType sliderType;

  @override
  Widget build(BuildContext context) {
    final values = sliderType.selected(category);
    final DTFilterRange(:min, :max) = sliderType.bounds;
    return DTSliderFieldLayout(
      title: sliderType.title(DTFiltersLocalizations.of(context)),
      leadingLabel: sliderType.valueLabel(values.min),
      trailingLabel: sliderType.valueLabel(values.max),
      slider: RangeSlider(
        min: min,
        max: max,
        divisions: sliderDivisions(sliderType.bounds),
        values: RangeValues(
          values.min.clamp(min, max),
          values.max.clamp(min, max),
        ),
        onChanged: (newValues) => sliderType.updateSelected(
          category,
          DTFilterRange(min: newValues.start, max: newValues.end),
        ),
      ),
    );
  }
}

/// Slider with one thumb of a [DTFilterValueType]. The value is read from the
/// store on every build, the filters screen rebuilds whenever the store
/// changes.
///
/// Extend it to change its look, see [DTSingleSliderFieldFactory].
class DTSingleSliderField extends StatelessWidget {
  const DTSingleSliderField({
    super.key,
    required this.sliderType,
    required this.category,
  });

  final DTFilterCategory category;
  final DTFilterValueType sliderType;

  @override
  Widget build(BuildContext context) {
    final DTFilterRange(:min, :max) = sliderType.bounds;
    final value = sliderType.selected(category).clamp(min, max);
    return DTSliderFieldLayout(
      title: sliderType.title(DTFiltersLocalizations.of(context)),
      trailingLabel: sliderType.valueLabel(value),
      slider: Slider(
        min: min,
        max: max,
        divisions: sliderDivisions(sliderType.bounds),
        value: value,
        onChanged: (newValue) => sliderType.updateSelected(category, newValue),
      ),
    );
  }
}

/// Number of steps of a slider between [bounds], at most 1000, or null when
/// the bounds are less than one apart.
int? sliderDivisions(DTFilterRange bounds) {
  final range = (bounds.max - bounds.min).toInt();
  return range > 1000 ? 1000 : (range > 0 ? range : null);
}

/// Labels row above a [slider] and a divider below it, shared by
/// [DTRangeSliderField] and [DTSingleSliderField].
class DTSliderFieldLayout extends StatelessWidget {
  const DTSliderFieldLayout({
    super.key,
    required this.title,
    required this.slider,
    required this.trailingLabel,
    this.leadingLabel,
  });

  final String title;
  final Widget slider;

  /// Shown on the left, e.g. the selected min of a range.
  final String? leadingLabel;

  /// Shown on the right, e.g. the selected max of a range.
  final String trailingLabel;

  static const _labelConstraints = BoxConstraints(
    minWidth: 70.0,
    maxWidth: 100.0,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .only(top: 16, bottom: 8),
      child: Column(
        children: <Widget>[
          Padding(
            padding: const .only(
              left: screenPadding,
              right: screenPadding,
              bottom: 4,
            ),
            child: Row(
              mainAxisAlignment: .spaceAround,
              children: <Widget>[
                Container(
                  constraints: _labelConstraints,
                  child: Text(leadingLabel ?? ''),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    title,
                    textAlign: .center,
                    style: filtersGreyStyle,
                  ),
                ),
                Container(
                  constraints: _labelConstraints,
                  child: Text(trailingLabel, textAlign: .right),
                ),
              ],
            ),
          ),
          Padding(
            padding: const .only(left: 13, right: 13, bottom: 8),
            child: slider,
          ),
          Padding(
            padding: const .only(left: screenPadding, right: screenPadding),
            child: Divider(
              color: Theme.of(context).colorScheme.onSurface,
              // TODO: check the result before was onBackgroud
              height: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
