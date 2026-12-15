import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';

// Category
class DTResetCategoryChildrenAction {
  const DTResetCategoryChildrenAction(this.category);

  final DTFilterCategory category;

  @override
  String toString() => 'DTResetCategoryChildrenAction(category: $category)';
}

class DTSetAsSelectedCategoryAction {
  const DTSetAsSelectedCategoryAction(this.category);

  final DTFilterCategory category;

  @override
  String toString() => 'DTSetAsSelectedCategoryAction(category: $category)';
}

// Filter
/// Stores [value] for [filter] in [category], null or a default value
/// restores the default value.
///
/// Ignored when [category] doesn't list [filter], see
/// [DTFilterCategory.filterFor].
class DTUpdateFilterAction<V extends Object> {
  const DTUpdateFilterAction(this.category, this.filter, this.value);

  final DTFilterCategory category;
  final DTFilterType<V> filter;
  final V? value;

  /// Copy of [stored] holding [value].
  DTFilterCategory applyTo(DTFilterCategory stored) =>
      stored.withValue(filter, value);

  @override
  String toString() =>
      'DTUpdateFilterAction(filter: ${filter.runtimeType}, value: $value, '
      'category: $category)';
}
