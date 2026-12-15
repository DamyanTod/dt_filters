import 'dart:collection';

import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/category/dt_filter_values.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';

/// Holds the selected values of every filter category.
///
/// Treat it as immutable: [filtersReducer] returns a new instance on change.
class DTFiltersState {
  /// [categories] holds at most one instance of each [DTFilterCategory] class.
  /// The app provides them, the state is empty by default.
  ///
  /// In debug mode it also asserts that the filters of each category have
  /// different keys, otherwise they would share one stored value.
  DTFiltersState({List<DTFilterCategory> categories = const []})
    : assert(
        categories.toSet().length == categories.length,
        'Each category class may appear once',
      ),
      assert(
        _duplicateKeys(categories) == null,
        'Each filter of a category needs its own DTFilterKey, filters with '
        'the same key share one value. Const keys with the same type and name '
        'are the same key. Duplicated: ${_duplicateKeys(categories)}',
      ),
      categories = List.unmodifiable(categories);

  /// Description of the keys used by several filters of one category, or
  /// null when every key is used once.
  static String? _duplicateKeys(List<DTFilterCategory> categories) {
    final duplicates = [
      for (final category in categories)
        for (final MapEntry(:key, :value) in _filtersByKey(category).entries)
          if (value.length > 1)
            '$key in ${category.runtimeType} '
                '(${value.map((filter) => filter.runtimeType).join(', ')})',
    ];
    return duplicates.isEmpty ? null : duplicates.join('; ');
  }

  static Map<DTFilterKey<Object>, List<DTFilterType>> _filtersByKey(
    DTFilterCategory category,
  ) {
    final filters = LinkedHashMap<DTFilterKey<Object>, List<DTFilterType>>(
      equals: identical,
      hashCode: identityHashCode,
    );
    for (final filter in category.generateChildren()) {
      (filters[filter.key] ??= []).add(filter);
    }
    return filters;
  }

  final List<DTFilterCategory> categories;

  /// Stored category of class [T].
  T? categoryOf<T extends DTFilterCategory>() =>
      categories.whereType<T>().firstOrNull;

  /// Stored instance of the same kind as [category], holding its values.
  DTFilterCategory? categoryFor(DTFilterCategory category) =>
      categories.where((stored) => stored == category).firstOrNull;

  /// Returns a new state where the stored category of the same kind is
  /// replaced by [category].
  DTFiltersState withCategory(DTFilterCategory category) => DTFiltersState(
    categories: [
      for (final stored in categories) stored == category ? category : stored,
    ],
  );

  /// Get searched filter.
  DTFilterCategory? selectedCategory() =>
      categories.where((category) => category.isSelected).firstOrNull;
}
