import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/category/dt_filter_values.dart';
import 'package:dt_filters/src/store/dt_filters_actions.dart';
import 'package:dt_filters/src/store/dt_filters_state.dart';

/// Returns a new [DTFiltersState] for filter actions, or [prev] untouched for
/// any other action.
DTFiltersState filtersReducer(DTFiltersState prev, dynamic action) =>
    switch (action) {
      final DTUpdateFilterAction<Object> update => _update(prev, update),
      DTResetCategoryChildrenAction(:final category) => _reset(prev, category),
      DTSetAsSelectedCategoryAction(:final category) => _select(prev, category),
      _ => prev,
    };

DTFiltersState _update(
  DTFiltersState state,
  DTUpdateFilterAction<Object> action,
) {
  final stored = state.categoryFor(action.category);
  if (stored == null || !stored.supports(action.key)) return state;
  return state.withCategory(action.applyTo(stored));
}

DTFiltersState _reset(DTFiltersState state, DTFilterCategory category) {
  final stored = state.categoryFor(category);
  if (stored == null) return state;
  return state.withCategory(stored.copyWith(values: const DTFilterValues()));
}

DTFiltersState _select(DTFiltersState state, DTFilterCategory category) {
  final target = state.categoryFor(category);
  if (target == null) return state;
  return DTFiltersState(
    categories: [
      for (final stored in state.categories)
        stored.copyWith(isSelected: stored == target),
    ],
  );
}
