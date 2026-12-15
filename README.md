# dt_filters

Generic Flutter package with the `DTFiltersScreen`, the `DTFilterCategory` and
filter type base classes, actions, `DTFiltersState` and `filtersReducer`.

The package defines no categories, filters, options or domain texts: the app
declares its own and injects the categories into the state.

## Screenshots

| Example list | Single category | Multiple categories |
| --- | --- | --- |
| <img src="https://raw.githubusercontent.com/DamyanTod/dt_filters/main/screenshots/examples_list.png" alt="List of the filter examples" width="250"> | <img src="https://raw.githubusercontent.com/DamyanTod/dt_filters/main/screenshots/single_category.png" alt="Filters of one category with search fields, checkboxes and a rating slider" width="250"> | <img src="https://raw.githubusercontent.com/DamyanTod/dt_filters/main/screenshots/multiple_categories.png" alt="Filters with a tab for each category" width="250"> |

## Running the example

The example offers single-category and multi-category screens for Food, Drinks,
Restaurants, Hotels and Events, demonstrating every filter type in several
variants. It includes web and iOS targets. From the repository root:

```sh
cd example
flutter pub get
flutter run -d chrome
# Or build a release bundle in example/build/web:
flutter build web
```

For the iOS simulator, run `flutter run -d ios` from the `example` directory.
For a physical device, set a unique bundle identifier and signing team in
Xcode.

## Usage

```dart
DTFiltersScreen(
  onSearch: (context, category) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ResultsScreen(category)),
  ),
);
```

Pass `categories` to choose what the screen shows. One category shows a single
screen without tabs, several show tabs and an empty list shows the empty view.
Without it, the screen shows every category of `DTFiltersState.categories`.
Every category passed must be in the state, otherwise an assert fails.

```dart
DTFiltersScreen(
  categories: [FoodCategory()],
  onSearch: (context, category) {},
);
```

## Categories and filters

A category lists its filters in `generateChildren()` and keeps a separate
value for each of them in an immutable `DTFilterValues`. Filters need no key
or id, also when one class is listed several times with different arguments.
A filter with its default value stores nothing. Read a value by passing the
filter to `valueOf`:

```dart
final foodTypes = category.valueOf(const FoodTypes()); // Set<FoodType>?
```

The filter you pass is matched to the listed one with `==`, which for `const`
filters means the same arguments. When the category lists only one filter of
that class, the class is enough, so `const PriceTypes()` also finds
`PriceTypes(max: 30)`.

Extend the base class matching how the filter is displayed:

| Base class | Value | Displayed as |
| --- | --- | --- |
| `DTFilterSingleChoiceType<T extends Enum>` | `T` | dropdown |
| `DTFilterMultipleChoiceSelectableType<T extends Enum>` | `Set<T>` | checkboxes |
| `DTFilterRangeType` | `DTFilterRange` | range slider between `bounds` |
| `DTFilterValueType` | `double` | slider with one thumb between `bounds` |
| `DTFilterSearchType` | `String` | text field |

A category supports exactly the filters it lists, so any category can reuse
any filter and a new filter needs no new action or reducer code. For example,
a food category with its own options:

```dart
enum FoodType { vegan, italian, sushi }

class FoodTypes extends DTFilterMultipleChoiceSelectableType<FoodType> {
  const FoodTypes();

  @override
  String title(DTFiltersLocalizations localizations) => 'Food types';

  @override
  List<FoodType> get options => FoodType.values;

  @override
  String optionLabel(FoodType option, DTFiltersLocalizations localizations) =>
      option.name;
}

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
  List<DTFilterType> generateChildren() => const [FoodTypes(), PriceTypes()];
}

class PriceTypes extends DTFilterRangeType {
  const PriceTypes();

  @override
  String title(DTFiltersLocalizations localizations) => 'Price';

  @override
  DTFilterRange get bounds => DTFilterRange(min: 0, max: 100);

  @override
  String valueLabel(double value) => '€ ${value.toInt()}';
}
```

A filter with one value, e.g. a maximum distance, extends `DTFilterValueType`
and sets the `defaultValue` meaning nothing is filtered out:

```dart
class DistanceTypes extends DTFilterValueType {
  const DistanceTypes();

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

Inject the categories of the app into the store state, which is empty by
default:

```dart
DTFiltersState(categories: [FoodCategory(), DrinksCategory()]);
```

`updateSelected` stores a value, and `updateAction` returns the
`DTUpdateFilterAction` for dispatching it yourself.

## Results count

The search button shows `Search` by default. Pass `resultsCount` to show the
number of results instead (`Show 12 results`). It is called when a category is
shown and after every filter change (debounced by `resultsCountDebounce`,
300 ms by default) with the stored category holding all its selected values.
A loader is shown while waiting, older answers are ignored and a failed
request falls back to `Search`. Passing a new closure on every build doesn't
trigger a request by itself.

```dart
DTFiltersScreen(
  resultsCount: (category) => switch (category) {
    FoodCategory c => api.countFood(
      types: c.valueOf(const FoodTypes()),
      minPrice: c.valueOf(const PriceTypes())?.min,
      maxPrice: c.valueOf(const PriceTypes())?.max,
    ),
    _ => api.count(category.selectedFilterValues()),
  },
  onSearch: (context, category) {},
);
```

By default the filters use an in-memory `DTDefaultFiltersStore`. To plug them
into your own state management (e.g. redux), configure a store at startup and
run `filtersReducer` from your reducer:

```dart
DTFilters.configure(
  DTCallbackFiltersStore(
    state: () => appStore.state.filters,
    dispatch: appStore.dispatch,
  ),
);
```

The filter widgets rebuild when an action dispatched through `DTFilters.store`
changes the state. If filter actions also reach your store another way, or it
applies them asynchronously, call `DTFilters.notifyChanged()` on its changes:

```dart
appStore.onChange.listen((_) => DTFilters.notifyChanged());
```

## Translations

The store keeps option keys (e.g. `FoodType.vegan`) and never display text,
so the language can change without losing the selected filters. The texts of
the screen come from `DTFiltersLocalizations`, which is English by default.
Extend it and override the texts you need, and add the texts of your own
categories and filters to the subclass:

```dart
class BgFiltersLocalizations extends DTFiltersLocalizations {
  const BgFiltersLocalizations();

  @override
  String get filters => 'Филтри';

  String get food => 'Храна';
}
```

When the app uses `gen-l10n`, read the texts from its generated class:

```dart
class AppFiltersLocalizations extends DTFiltersLocalizations {
  const AppFiltersLocalizations(this.l10n);

  final AppLocalizations l10n;

  @override
  String get filters => l10n.filters;
}
```

Pass it to the screen:

```dart
DTFiltersScreen(
  localizations: const BgFiltersLocalizations(),
  onSearch: (context, category) {},
);
```

Or provide it to every filters widget of the app with a scope, for example in
the `MaterialApp.builder`:

```dart
MaterialApp(
  builder: (context, child) => DTFiltersLocalizationsScope(
    localizations: AppFiltersLocalizations(AppLocalizations.of(context)),
    child: child!,
  ),
);
```

`DTFilterCategory.selectedFilterValues` takes the localizations too:

```dart
category.selectedFilterValues(DTFiltersLocalizations.of(context));
```

## License

MIT, see [LICENSE](LICENSE).
