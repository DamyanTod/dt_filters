import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/category/dt_filter_values.dart';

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
/// Stores [value] under [key] in [category], null restores the default value.
///
/// Ignored when [category] has no filter with [key].
class DTUpdateFilterAction<V extends Object> {
  const DTUpdateFilterAction(this.category, this.key, this.value);

  final DTFilterCategory category;
  final DTFilterKey<V> key;
  final V? value;

  /// Copy of [stored] holding [value].
  DTFilterCategory applyTo(DTFilterCategory stored) =>
      stored.copyWith(values: stored.values.set(key, value));

  @override
  String toString() =>
      'DTUpdateFilterAction(key: $key, value: $value, category: $category)';
}
