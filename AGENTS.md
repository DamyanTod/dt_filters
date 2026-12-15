# dt_filters: guide for coding agents

This file explains how to use and change `dt_filters` correctly. Read it before
you write code that uses the package or code inside the package. For the user
documentation, see [README.md](README.md). For a runnable app, see
[example/lib/main.dart](example/lib/main.dart).

## What the package is

A generic Flutter filters screen. The package provides:

- `DTFiltersScreen`: a screen with one tab per category, a clear button for
  each tab, a search button and an empty view.
- The base classes of categories (`DTFilterCategory`) and filters
  (`DTFilterType` and its five subclasses).
- An immutable state (`DTFiltersState`), actions and a pure reducer
  (`filtersReducer`).
- A pluggable store (`DTFiltersStore`), so the package works on its own or
  inside redux, bloc or any other state management.
- Replaceable widgets (`DTFiltersWidgets` factories resolved from `get_it`).
- Replaceable texts (`DTFiltersLocalizations`), English by default.

The package has **no domain knowledge**. It defines no categories, filters,
options or domain texts. The app declares them and injects the categories into
the state.

Dependencies: `flutter` and `get_it` only. Dart `>=3.10`.

Import everything through the single public library:

```dart
import 'package:dt_filters/dt_filters.dart';
```

Never import `package:dt_filters/src/...` from outside the package.

## Core concepts

| Concept | Type | Role |
| --- | --- | --- |
| Category | `DTFilterCategory` | Group of filters shown as one tab. Holds `isSelected` and `values`. |
| Filter | `DTFilterType<V>` | One filter. Stores a value of type `V` under its `key`. |
| Key | `DTFilterKey<V>` | Identifies a value. Compared by **identity**. |
| Values | `DTFilterValues` | Immutable map of key to value for one category. |
| State | `DTFiltersState` | List of categories, at most one instance per class. |
| Store | `DTFiltersStore` | Holds the state and dispatches actions. |
| Entry point | `DTFilters` | Static access to `store`, `changes` and `locator`. |

### Filter base classes

Extend the class that matches how the filter is displayed:

| Base class | Value type | Default value | Widget |
| --- | --- | --- | --- |
| `DTFilterSingleChoiceType<T extends Enum>` | `T` | you define it | dropdown |
| `DTFilterMultipleChoiceSelectableType<T extends Enum>` | `Set<T>` | empty set | checkboxes, collapsed to `collapsedOptionsCount` (3) options |
| `DTFilterRangeType` | `DTFilterRange` | the whole `bounds` | range slider |
| `DTFilterValueType` | `double` | you define it | slider with one thumb |
| `DTFilterSearchType` | `String` | `''` (blank counts as default) | text field |

### Rules of the data model

- **The default value is never stored.** `updateAction` stores `null` for a
  default value. `valueOf(key)` returns `null` when the filter has its
  default value, and `filterType.selected(category)` returns the default value.
- **Categories are equal by class.** Two instances of the same category class
  are `==`. The state holds one instance per class, and `categoryFor`
  finds the stored instance from any instance of the same class.
- **Keys are equal by identity.** Always declare a key as a `static const`
  and use that one instance everywhere.
- **Every filter of a category needs its own key.** Filters with the same key
  share one value. Dart makes `const` keys with the same type and name one
  instance, so give each key a unique name within its category. An assert in
  `DTFiltersState` catches duplicates. To list one filter class several times
  in a category, pass the key through the constructor:

  ```dart
  class AmountType extends DTFilterRangeType {
    const AmountType(this.key, this.label, this.max);

    static const priceKey = DTFilterKey<DTFilterRange>('price');
    static const areaKey = DTFilterKey<DTFilterRange>('area');

    @override
    final DTFilterKey<DTFilterRange> key;
    final String label;
    final double max;

    @override
    String title(DTFiltersLocalizations localizations) => label;

    @override
    DTFilterRange get bounds => DTFilterRange(min: 0, max: max);
  }

  // generateChildren() => const [
  //   AmountType(AmountType.priceKey, 'Price', 1000),
  //   AmountType(AmountType.areaKey, 'Area', 200),
  // ];
  ```
- **A category only supports the filters it lists** in `generateChildren()`.
  The reducer ignores an update whose key isn't listed there.
- **The store keeps option keys, not display text.** Labels come from
  `DTFiltersLocalizations` at build time, so the language can change without
  losing selections.

## Minimal setup

```dart
import 'package:dt_filters/dt_filters.dart';
import 'package:flutter/material.dart';

void main() {
  DTFilters.configure(
    DTDefaultFiltersStore(DTFiltersState(categories: const [FoodCategory()])),
  );
  runApp(const MaterialApp(home: FiltersPage()));
}

class FiltersPage extends StatelessWidget {
  const FiltersPage({super.key});

  @override
  Widget build(BuildContext context) => DTFiltersScreen(
    onSearch: (context, category) => Navigator.of(context).pop(category),
  );
}
```

The state is **empty by default**. If you don't inject categories, the screen
shows the empty view.

## Adding a filter

1. Pick the base class from the table above.
2. Declare the key as `static const` with the exact value type.
3. Implement `key`, `title`, and the abstract members of the base class.
4. Make the constructor `const`.

```dart
enum FoodType { vegan, italian, sushi }

class FoodTypes extends DTFilterMultipleChoiceSelectableType<FoodType> {
  const FoodTypes();

  static const foodTypesKey = DTFilterKey<Set<FoodType>>('foodTypes');

  @override
  DTFilterKey<Set<FoodType>> get key => foodTypesKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Food types';

  @override
  List<FoodType> get options => FoodType.values;

  @override
  String optionLabel(FoodType option, DTFiltersLocalizations localizations) =>
      switch (option) {
        .vegan => 'Vegan',
        .italian => 'Italian',
        .sushi => 'Sushi',
      };
}
```

Single choice: set `defaultValue` to the option that means "no filter":

```dart
enum SizeOption { any, small, large }

class SizeType extends DTFilterSingleChoiceType<SizeOption> {
  const SizeType();

  static const sizeKey = DTFilterKey<SizeOption>('size');

  @override
  DTFilterKey<SizeOption> get key => sizeKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Size';

  @override
  SizeOption get defaultValue => .any;

  @override
  List<SizeOption> get options => SizeOption.values;

  @override
  String optionLabel(SizeOption option, DTFiltersLocalizations localizations) =>
      switch (option) {
        .any => 'Any',
        .small => 'Small',
        .large => 'Large',
      };
}
```

Range: the default is the whole `bounds`. Parameters let one class serve
several categories:

```dart
class PriceType extends DTFilterRangeType {
  const PriceType({this.min = 0, this.max = 1000, this.symbol = '€'});

  static const priceKey = DTFilterKey<DTFilterRange>('price');

  final double min;
  final double max;
  final String symbol;

  @override
  DTFilterKey<DTFilterRange> get key => priceKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Price';

  @override
  DTFilterRange get bounds => DTFilterRange(min: min, max: max);

  @override
  String valueLabel(double value) => '$symbol ${value.toInt()}';
}
```

Single value: set `defaultValue` to the bound that filters nothing out:

```dart
class DistanceType extends DTFilterValueType {
  const DistanceType();

  static const distanceKey = DTFilterKey<double>('distance');

  @override
  DTFilterKey<double> get key => distanceKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Max distance';

  @override
  DTFilterRange get bounds => DTFilterRange(min: 0, max: 50);

  @override
  double get defaultValue => bounds.max;

  @override
  String valueLabel(double value) => '${value.toInt()} km';
}
```

Search:

```dart
class QueryType extends DTFilterSearchType {
  const QueryType();

  static const queryKey = DTFilterKey<String>('query');

  @override
  DTFilterKey<String> get key => queryKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Name';

  @override
  String hint(DTFiltersLocalizations localizations) => 'Type a name';
}
```

## Adding a category

Every category needs `title`, `copyWith` that returns **its own type**, and
`generateChildren`. Forward `isSelected` and `values` to `super`.

```dart
class FoodCategory extends DTFilterCategory {
  const FoodCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Food';

  @override
  FoodCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      FoodCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [
    FoodTypes(),
    PriceType(max: 100),
    DistanceType(),
  ];
}
```

Then add it to the state that you pass to the store:
`DTFiltersState(categories: const [FoodCategory(), DrinksCategory()])`.

A new filter or category needs **no new action and no reducer change**.

## Reading and writing values

```dart
final state = DTFilters.store.state;
final food = state.categoryOf<FoodCategory>();             // stored instance
final types = food?.valueOf(FoodTypes.foodTypesKey);       // Set<FoodType>?, null = default
final price = const PriceType(max: 100).selected(food!);   // DTFilterRange, never null

const FoodTypes().toggle(food, .vegan, isSelected: true);  // multiple choice
const DistanceType().updateSelected(food, 10);             // any filter
food.resetChildren();                                      // clear the category
food.setAsSelected();                                      // mark as the searched one
final selected = state.selectedCategory();

// Labels for chips or a summary, starting with the category title:
food.selectedFilterValues(DTFiltersLocalizations.of(context));
```

Use `valueOf` when you need to know whether the user set a value. Use
`selected` when you need the effective value. `selected` (and so
`selectedFilterValues`) reads the stored instance from `DTFilters.store`, so a
`const` instance works. It reads the category's own `values` only when the
category isn't in the store.

## DTFiltersScreen

```dart
DTFiltersScreen(
  onSearch: (context, category) {},           // required, called after setAsSelected
  categories: const [FoodCategory()],         // optional subset, default: all in state
  resultsCount: (category) => api.count(category), // optional Future<int>
  resultsCountDebounce: const Duration(milliseconds: 300),
  onReload: () async {},                      // optional, used by the empty view
  localizations: const MyFiltersLocalizations(),   // optional
);
```

- `categories`: one category shows no tabs, several show tabs, and an empty
  list shows the empty view. The screen still reads the values from the
  store, so every category passed here must be in the state (asserted).
- `resultsCount` runs when a category is shown and, debounced, after each
  change of the category values. It ignores answers that arrive late, and on
  an error the button shows `Search` again. A new closure alone doesn't
  trigger a request, so an inline closure is fine.

## Plugging into your own state management

By default `DTFilters.store` is an in-memory `DTDefaultFiltersStore`. To keep
the filters in your app state (redux example):

```dart
// app_state.dart
class AppState {
  const AppState({required this.filters});
  final DTFiltersState filters;
}

// app_reducer.dart
AppState appReducer(AppState prev, dynamic action) =>
    AppState(filters: filtersReducer(prev.filters, action));

// main.dart
final store = Store<AppState>(
  appReducer,
  initialState: AppState(
    filters: DTFiltersState(categories: const [FoodCategory()]),
  ),
);
DTFilters.configure(
  DTCallbackFiltersStore(
    state: () => store.state.filters,
    dispatch: store.dispatch,
  ),
);
```

- `filtersReducer` is pure and returns `prev` for unknown actions, so you can
  combine it safely.
- Call `DTFilters.configure` **once, before `runApp`**.
- The widgets rebuild on `DTFilters.changes`, which fires when an action
  dispatched **through `DTFilters.store`** changes the state. If you dispatch
  filter actions straight to your own store, or your store applies them
  asynchronously (e.g. bloc), call `DTFilters.notifyChanged()` from its change
  stream:

  ```dart
  store.onChange.listen((_) => DTFilters.notifyChanged());
  ```

## Customising widgets

Each widget of the screen comes from a factory in `DTFiltersWidgets`, resolved
from `DTFilters.locator` (default `GetIt.instance`). To replace one, subclass
the widget and register the constructor of the subclass:

```dart
class BrandFiltersButton extends DTFiltersButton {
  const BrandFiltersButton({
    super.key,
    required super.textLabel,
    required super.onPressed,
    super.type,
    super.isLoading,
  });

  @override
  Widget build(BuildContext context) =>
      FilledButton(onPressed: onPressed, child: Text(textLabel));
}

GetIt.I.registerSingleton<DTFiltersButtonFactory>(BrandFiltersButton.new);
```

| Factory typedef | Default widget |
| --- | --- |
| `DTFiltersButtonFactory` | `DTFiltersButton` |
| `DTFiltersSearchButtonFactory` | `DTFiltersSearchButton` |
| `DTDropDownFieldFactory` | `DTDropDownField` |
| `DTRangeSliderFieldFactory` | `DTRangeSliderField` |
| `DTSingleSliderFieldFactory` | `DTSingleSliderField` |
| `DTCheckboxPickerFieldsFactory` | `DTCheckboxPickerFields` |
| `DTSearchTextFieldFactory` | `DTSearchTextField` |
| `DTFiltersEmptyViewFactory` | `DTFiltersEmptyView` |

To keep the package's registrations out of the app's global locator, pass your
own: `DTFilters.configure(store, locator: GetIt.asNewInstance())`.

The default widgets use `Theme.of(context).colorScheme` and `textTheme`. Style
them through the app `ThemeData` before you replace them.

## Translations

```dart
class BgFiltersLocalizations extends DTFiltersLocalizations {
  const BgFiltersLocalizations();

  @override
  String get filters => 'Филтри';

  @override
  String searchWithResults(int count) => 'Покажи $count резултата';

  String get food => 'Храна'; // app texts can live here too
}
```

Provide it with `DTFiltersScreen(localizations: ...)`, or for the whole app
with `DTFiltersLocalizationsScope` in `MaterialApp.builder`. Inside `title`
and `optionLabel`, use the `localizations` argument (cast it to your subclass
if it holds your texts). Never hard-code a language there.

## Testing

- Give every test a fresh store and locator, because both are global:

  ```dart
  late GetIt locator;

  setUp(() {
    locator = GetIt.asNewInstance();
    DTFilters.configure(
      DTDefaultFiltersStore(DTFiltersState(categories: const [FoodCategory()])),
      locator: locator,
    );
  });

  tearDown(() => locator.reset());
  ```

- Test the reducer as a pure function:

  ```dart
  final state = filtersReducer(
    DTFiltersState(categories: const [FoodCategory()]),
    const FoodTypes().updateAction(const FoodCategory(), {FoodType.vegan}),
  );
  expect(
    state.categoryOf<FoodCategory>()!.valueOf(FoodTypes.foodTypesKey),
    {FoodType.vegan},
  );
  ```

- Wrap widget tests in `MaterialApp` (the widgets need `Theme`, `Material`
  and `Navigator`).
- For `resultsCount`, use `tester.pump(debounce)` to pass the debounce.

## Do and don't

Do:

- Declare keys as `static const` on the filter class.
- Make filters and categories `const` and immutable.
- Return the concrete subtype from `copyWith`.
- Keep the default value at the "no filter" option, so `isDefault` and the
  clear button work.
- Use enum options, and map them to text only in `optionLabel`.
- Use dot shorthands and switch expressions (Dart 3.10).

Don't:

- Don't create a `DTFilterKey` inline (`DTFilterKey('x')`) at the call site.
  Keys compare by identity, so the lookup always fails.
- Don't put two instances of the same category class in `DTFiltersState`. An
  assert fails.
- Don't give two filters of one category the same key, or two keys of one
  category the same name and type. They would share one value, and an assert
  fails.
- Don't mutate `DTFiltersState`, `DTFilterValues` or the sets you read.
  Dispatch an action instead.
- Don't store display text or translated strings in values.
- Don't add app-specific categories, filters, texts or assets to this
  package.
- Don't import `src/` files from outside the package.

## Working on the package itself

```
lib/
  dt_filters.dart              public library, exports only
  src/
    dt_filters_screen.dart     DTFiltersScreen
    dt_filters_widgets.dart    factory typedefs and DTFiltersWidgets
    dt_filters_localizations.dart
    constants/dt_styles.dart
    models/category/           DTFilterCategory, DTFilterKey, DTFilterValues
    models/type/dt_view.dart   DTFilterType and its subclasses, DTFilterRange
    store/                     state, actions, reducer, store, DTFilters
    widgets/                   default widgets
test/                          unit and widget tests, test/support has fixtures
example/                       runnable app
```

- Export every new public file from `lib/dt_filters.dart`.
- Keep the dependencies to `flutter` and `get_it`. A new dependency needs a
  team decision.
- Keep the package independent: no imports, assets or config from any app.
- A new display kind needs:
  1. a value in `DTFilterViewType`
  2. a base class in `dt_view.dart`
  3. a widget and its factory in `DTFiltersWidgets`
  4. a branch in `DTFiltersScreen`
  5. tests
- Breaking API changes need a major version bump (or a minor one while the
  version is below 1.0) and an entry in `CHANGELOG.md`.

Checks, which must all pass, run from the repository root:

```sh
flutter pub get
flutter analyze
flutter test
(cd example && flutter pub get && flutter analyze)
flutter pub publish --dry-run   # validates only, never uploads
```
