import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';
import 'package:dt_filters/src/store/dt_filters_actions.dart';
import 'package:dt_filters/src/store/dt_filters_store.dart';

part 'dt_filter_values.dart';

/// Group of filters shown together, e.g. a tab of the filters screen.
///
/// A category supports the filters listed by [generateChildren] and keeps a
/// separate value for each of them in [values]. Two instances of the same
/// class are equal, the store keeps one instance of each class.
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

  /// Value stored for [filter], null when it has its default value or the
  /// category doesn't list it. See [filterFor] for how [filter] is matched.
  V? valueOf<V extends Object>(DTFilterType<V> filter) =>
      switch (_resolve(filter)) {
        (_, final slot) => switch (values._get(slot)) {
          final V value => value,
          _ => null,
        },
        null => null,
      };

  /// Copy holding [value] for [filter], a null or default value is not
  /// stored. Unchanged when the category doesn't list [filter].
  ///
  /// Use it to build a category with preset values, e.g. for the initial
  /// state. At runtime dispatch [DTFilterType.updateAction] instead.
  DTFilterCategory withValue<V extends Object>(
    DTFilterType<V> filter,
    V? value,
  ) {
    final (child, slot) = _resolve(filter) ?? (null, null);
    if (child == null || slot == null) return this;
    final isDefault = switch ((child, value)) {
      (_, null) => true,
      (final DTFilterType<V> child, final value?) => child.isDefaultValue(
        value,
      ),
      (_, final value?) => filter.isDefaultValue(value),
    };
    return copyWith(values: values._set(slot, isDefault ? null : value));
  }

  /// Filter of [generateChildren] matching [filter], null when none does.
  ///
  /// A child matches when it is `==` to [filter], which for `const` filters
  /// means the same arguments, or when it is the only child of the same
  /// class. Each child keeps its own value, also when a class is listed
  /// several times.
  DTFilterType<V>? filterFor<V extends Object>(DTFilterType<V> filter) =>
      switch (_resolve(filter)) {
        (final DTFilterType<V> child, _) => child,
        _ => null,
      };

  /// Whether [filterFor] finds a child for [filter].
  bool supports(DTFilterType filter) => _resolve(filter) != null;

  (DTFilterType, _Slot)? _resolve(DTFilterType filter) {
    final children = generateChildren();
    var index = children.indexWhere((child) => child == filter);
    if (index < 0) {
      final sameClass = [
        for (final (i, child) in children.indexed)
          if (child.runtimeType == filter.runtimeType) i,
      ];
      assert(
        sameClass.length <= 1,
        '$runtimeType lists ${filter.runtimeType} ${sameClass.length} times '
        'and none is == $filter. Use the const instance listed in '
        'generateChildren().',
      );
      if (sameClass.length != 1) return null;
      index = sameClass.single;
    }
    final child = children[index];
    final occurrence = children
        .take(index)
        .where((other) => other.runtimeType == child.runtimeType)
        .length;
    return (child, (child.runtimeType, occurrence));
  }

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
