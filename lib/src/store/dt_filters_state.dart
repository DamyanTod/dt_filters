import 'package:dt_filters/src/models/category/dt_filter_category.dart';

/// Holds the selected values of every filter category.
///
/// Treat it as immutable: [filtersReducer] returns a new instance on change.
class DTFiltersState {
  /// [categories] holds at most one instance of each [DTFilterCategory] class.
  /// The app provides them, the state is empty by default.
  ///
  /// In debug mode it also asserts that no category lists the same filter
  /// twice, both would show and edit the first one's value.
  DTFiltersState({List<DTFilterCategory> categories = const []})
    : assert(
        categories.toSet().length == categories.length,
        'Each category class may appear once',
      ),
      assert(
        _repeatedFilters(categories) == null,
        'A category lists the same filter twice: '
        '${_repeatedFilters(categories)}',
      ),
      categories = List.unmodifiable(categories);

  /// Categories listing an `==` filter twice, or null when there are none.
  static String? _repeatedFilters(List<DTFilterCategory> categories) {
    final repeated = [
      for (final category in categories)
        if (category.generateChildren() case final children
            when children.toSet().length != children.length)
          '${category.runtimeType}',
    ];
    return repeated.isEmpty ? null : repeated.join(', ');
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
