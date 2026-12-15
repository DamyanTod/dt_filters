import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/models/category/dt_filter_values.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';
import 'package:dt_filters/src/store/dt_filters_actions.dart';
import 'package:dt_filters/src/store/dt_filters_store.dart';

/// Group of filters shown together, e.g. a tab of the filters screen.
///
/// A category supports the filters listed by [generateChildren] and stores
/// their [values] by [DTFilterKey]. Two instances of the same class are equal,
/// the store keeps one instance of each class.
abstract class DTFilterCategory {
  const DTFilterCategory({
    this.isSelected = false,
    this.values = const DTFilterValues(),
  });

  /// Whether this is the category the user searched with, see [setAsSelected].
  ///
  /// The user may change the filters of several categories, but a search
  /// uses only one of them. At most one stored category is selected.
  final bool isSelected;

  /// Values of the filters, missing ones have their default value.
  final DTFilterValues values;

  /// Name of the category, displayed in the tabs and the selected values.
  String title(DTFiltersLocalizations localizations);

  /// Content displayed in the filters screen.
  List<DTFilterType> generateChildren();

  DTFilterCategory copyWith({bool? isSelected, DTFilterValues? values});

  /// Value stored for [key], null when the filter has its default value.
  V? valueOf<V extends Object>(DTFilterKey<V> key) => values.get(key);

  /// Whether one of [generateChildren] stores its value under [key].
  bool supports(DTFilterKey<Object> key) =>
      generateChildren().any((filterType) => identical(filterType.key, key));

  /// Checking if the can display clear button in the search scene.
  bool areChildrenInDefaultState() =>
      generateChildren().every((filterType) => filterType.isDefault(this));

  /// Called after clear button.
  void resetChildren() =>
      DTFilters.store.dispatch(DTResetCategoryChildrenAction(this));

  /// Called after pressing search or show buttons in search scene in order to see the properties.
  void setAsSelected() =>
      DTFilters.store.dispatch(DTSetAsSelectedCategoryAction(this));

  /// Texts of the selected filter values, preceded by the category [title].
  /// Empty when every filter has its default value.
  ///
  /// Values are read like [DTFilterType.selected], from the store. Pass the
  /// [localizations] the labels expect, e.g. `DTFiltersLocalizations.of`.
  List<String> selectedFilterValues([
    DTFiltersLocalizations localizations = const DTFiltersLocalizations(),
  ]) {
    final values = [
      for (final filterType in generateChildren())
        ...filterType.selectedLabels(this, localizations),
    ];
    return values.isEmpty ? values : [title(localizations), ...values];
  }

  @override
  bool operator ==(Object other) => other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => '$runtimeType(isSelected: $isSelected, values: $values)';
}
