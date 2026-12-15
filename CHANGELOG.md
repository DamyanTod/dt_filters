## 0.1.4

- `DTFiltersState` asserts that the filters of each category have different
  keys. Filters with the same key share one stored value, which also happens
  when two `const` keys have the same type and name.
- Document how to list one filter class several times in a category by
  passing its key to the constructor.

## 0.1.3

- Fix the search button throwing when labels cast the localizations to an app
  subclass. It now detects changes by comparing `DTFilterValues`, which have
  `==` and `hashCode` (sets are compared by content).
- Range labels from `selectedFilterValues` use `valueLabel` (`min: € 10`
  instead of `min: 10.0`).
- `DTFiltersScreen` asserts that every passed category is in the state.
- Add `DTFilters.notifyChanged()` for stores that change outside of
  `DTFilters.store`. `DTFilters.changes` now fires only when the state changes.
- `DTFilterType.selected` reads a category that is not in the store from its
  own `values`.
- A new `resultsCount` closure no longer requests a new count by itself.
- Add `collapsedOptionsCount` and `hasHiddenOptions` to
  `DTFilterMultipleChoiceSelectableType`.
- Filter titles use the theme instead of `Colors.grey`.
- The search bar and `DTFiltersButton` grow with large text, the tab clear
  button is easier to tap, and the empty view without `onReload` is no longer
  a disabled button.

## 0.1.2

- Expand the example app: a list of single and multiple category screens, and
  Hotels and Events categories showing every filter type in several variants.
- Bundle Material Icons in the example app.

## 0.1.1

- Add buildable web and iOS targets for the example app.
- Link to the package repository.

## 0.1.0

- Initial release: `DTFiltersScreen`, filter categories and types, `DTFiltersState`,
  actions, `filtersReducer`, pluggable `DTFiltersStore` and `DTFiltersLocalizations`.
