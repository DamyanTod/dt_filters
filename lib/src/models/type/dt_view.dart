import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/store/dt_filters_actions.dart';
import 'package:dt_filters/src/store/dt_filters_store.dart';

/// How a [DTFilterType] is displayed in the filters screen.
enum DTFilterViewType {
  /// This DTFilterType must be with Search dropdown menu.
  singleChoiceSelectable,

  /// Range slider with min and max values for picking.
  rangeSlider,

  /// Slider with one value for picking.
  singleSlider,

  /// Multiple choice of List View representation with checkboxes.
  multipleChoiceSelectable,

  /// Search field view for typing.
  search,
}

/// One filter of a [DTFilterCategory], holding a value of type [V].
///
/// A category supports the filter by listing it in
/// [DTFilterCategory.generateChildren], no other change is needed. The
/// category keeps a separate value for each filter it lists, also when it
/// lists one class several times, so filters need no key or id.
///
/// Make filters `const`: a filter passed to [selected] or
/// [DTFilterCategory.valueOf] is matched to the listed one with `==`, see
/// [DTFilterCategory.filterFor].
abstract class DTFilterType<V extends Object> {
  const DTFilterType();

  DTFilterViewType get viewType;

  /// Title displayed above the filter.
  String title(DTFiltersLocalizations localizations);

  /// Value used when nothing is stored.
  V get defaultValue;

  /// Whether [value] is the default one, such values are not stored.
  bool isDefaultValue(V value) => value == defaultValue;

  /// Value stored for [parent], or the default value.
  ///
  /// Reads the stored instance of the category from [DTFilters.store], so any
  /// instance of the category class works (e.g. a `const` one). [parent]'s
  /// own [DTFilterCategory.values] are used only when the category is not in
  /// the store. Use [DTFilterCategory.valueOf] to read a detached instance.
  V selected(DTFilterCategory parent) {
    final category = _stored(parent);
    return category.valueOf(this) ??
        (category.filterFor(this) ?? this).defaultValue;
  }

  /// Whether [parent] holds the default value for this filter.
  bool isDefault(DTFilterCategory parent) =>
      _stored(parent).valueOf(this) == null;

  /// Action which stores [value] for [parent], the reducer drops a default
  /// value.
  DTUpdateFilterAction<V> updateAction(DTFilterCategory parent, V value) =>
      DTUpdateFilterAction(parent, this, value);

  /// Update store with the [value].
  void updateSelected(DTFilterCategory parent, V value) =>
      DTFilters.store.dispatch(updateAction(parent, value));

  /// Texts of the selected values of [parent], empty when [isDefault].
  List<String> selectedLabels(
    DTFilterCategory parent,
    DTFiltersLocalizations localizations,
  );

  static DTFilterCategory _stored(DTFilterCategory parent) =>
      DTFilters.store.state.categoryFor(parent) ?? parent;
}

/// Filter with one selected option out of [options], shown as a dropdown.
abstract class DTFilterSingleChoiceType<T extends Enum>
    extends DTFilterType<T> {
  const DTFilterSingleChoiceType();

  @override
  DTFilterViewType get viewType => .singleChoiceSelectable;

  /// Every option, in display order.
  List<T> get options;

  /// Text displayed for [option].
  String optionLabel(T option, DTFiltersLocalizations localizations);

  @override
  List<String> selectedLabels(
    DTFilterCategory parent,
    DTFiltersLocalizations localizations,
  ) => isDefault(parent)
      ? const []
      : [optionLabel(selected(parent), localizations)];
}

/// Filter with any number of selected [options], shown as checkboxes.
abstract class DTFilterMultipleChoiceSelectableType<T extends Enum>
    extends DTFilterType<Set<T>> {
  const DTFilterMultipleChoiceSelectableType();

  /// Default of [collapsedOptionsCount].
  static const showLessCount = 3;

  @override
  DTFilterViewType get viewType => .multipleChoiceSelectable;

  /// Number of options shown while the list is collapsed. The "Show More"
  /// button appears only when there are more [options].
  int get collapsedOptionsCount => showLessCount;

  /// Whether some [options] are hidden while the list is collapsed.
  bool get hasHiddenOptions => options.length > collapsedOptionsCount;

  /// Every option, in display order.
  List<T> get options;

  /// Text displayed for [option].
  String optionLabel(T option, DTFiltersLocalizations localizations);

  @override
  Set<T> get defaultValue => const <Never>{};

  @override
  bool isDefaultValue(Set<T> value) => value.isEmpty;

  /// Selects or unselects [option] for [parent], keeping the other options.
  void toggle(DTFilterCategory parent, T option, {required bool isSelected}) {
    final options = {...selected(parent)};
    isSelected ? options.add(option) : options.remove(option);
    updateSelected(parent, Set.unmodifiable(options));
  }

  @override
  List<String> selectedLabels(
    DTFilterCategory parent,
    DTFiltersLocalizations localizations,
  ) {
    final picked = selected(parent);
    return [
      for (final option in options)
        if (picked.contains(option)) optionLabel(option, localizations),
    ];
  }

  /// First [collapsedOptionsCount] options, displayed while the list is
  /// collapsed.
  List<T> get showLessOptions => options.take(collapsedOptionsCount).toList();
}

/// Selected range of a [DTFilterRangeType], [min] is never above [max].
final class DTFilterRange {
  const DTFilterRange._({required this.min, required this.max});

  factory DTFilterRange({required double min, required double max}) {
    if (min > max) {
      throw ArgumentError.value(min, 'min', 'Must not be above max $max');
    }
    return DTFilterRange._(min: min, max: max);
  }

  final double min;
  final double max;

  DTFilterRange copyWith({double? min, double? max}) =>
      DTFilterRange(min: min ?? this.min, max: max ?? this.max);

  @override
  bool operator ==(Object other) =>
      other is DTFilterRange && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => 'DTFilterRange(min: $min, max: $max)';
}

/// Filter with a selected [DTFilterRange] inside [bounds], shown as a range
/// slider.
abstract class DTFilterRangeType extends DTFilterType<DTFilterRange> {
  const DTFilterRangeType();

  @override
  DTFilterViewType get viewType => .rangeSlider;

  /// Lowest and highest values of the slider.
  DTFilterRange get bounds;

  /// The whole [bounds], nothing is filtered out.
  @override
  DTFilterRange get defaultValue => bounds;

  /// Text displayed for a selected [value], e.g. with a currency.
  String valueLabel(double value) => '${value.toInt()}';

  @override
  List<String> selectedLabels(
    DTFilterCategory parent,
    DTFiltersLocalizations localizations,
  ) {
    final range = selected(parent);
    final bounds = this.bounds;
    return [
      if (range.min != bounds.min)
        '${localizations.min}: ${valueLabel(range.min)}',
      if (range.max != bounds.max)
        '${localizations.max}: ${valueLabel(range.max)}',
    ];
  }
}

/// Filter with one selected value inside [bounds], shown as a slider with a
/// single thumb, e.g. a maximum distance.
///
/// Override [defaultValue] with the value meaning nothing is filtered out,
/// usually `bounds.min` or `bounds.max`.
abstract class DTFilterValueType extends DTFilterType<double> {
  const DTFilterValueType();

  @override
  DTFilterViewType get viewType => .singleSlider;

  /// Lowest and highest values of the slider.
  DTFilterRange get bounds;

  /// Text displayed for a selected [value], e.g. with a currency.
  String valueLabel(double value) => '${value.toInt()}';

  @override
  List<String> selectedLabels(
    DTFilterCategory parent,
    DTFiltersLocalizations localizations,
  ) => isDefault(parent) ? const [] : [valueLabel(selected(parent))];
}

/// Filter with free text, shown as a text field.
abstract class DTFilterSearchType extends DTFilterType<String> {
  const DTFilterSearchType();

  @override
  DTFilterViewType get viewType => .search;

  @override
  String get defaultValue => '';

  /// Text displayed in the empty field.
  String? hint(DTFiltersLocalizations localizations) => null;

  /// Blank text is kept while typing but counts as the default value.
  @override
  bool isDefault(DTFilterCategory parent) => selected(parent).trim().isEmpty;

  @override
  List<String> selectedLabels(
    DTFilterCategory parent,
    DTFiltersLocalizations localizations,
  ) => isDefault(parent) ? const [] : [selected(parent)];
}
