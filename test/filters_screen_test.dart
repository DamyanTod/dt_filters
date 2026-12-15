import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dt_filters/dt_filters.dart';

import 'support/test_filters.dart';

void main() {
  setUp(
    () => DTFilters.configure(
      DTDefaultFiltersStore(DTFiltersState(categories: testCategories)),
    ),
  );

  test('the state has no categories by default', () {
    expect(DTFiltersState().categories, isEmpty);
  });

  test('reducer updates and resets a category', () {
    const category = HomesCategory();
    const SizeType().updateSelected(category, .large);
    expect(
      _stored<HomesCategory>()?.valueOf(SizeType.sizeKey),
      SizeOption.large,
    );
    expect(category.areChildrenInDefaultState(), isFalse);

    category.resetChildren();
    expect(category.areChildrenInDefaultState(), isTrue);
  });

  test('selected category exposes its filter values', () {
    const category = RoomsCategory();
    const SizeType().updateSelected(category, .large);
    const RulesType().toggle(category, .pets, isSelected: true);
    category.setAsSelected();

    final selected = DTFilters.store.state.selectedCategory();
    expect(selected, isA<RoomsCategory>());
    expect(selected?.valueOf(ExtrasType.extrasKey), isNull);
    expect(selected?.selectedFilterValues(), ['Rooms', 'Large', 'pets']);
  });

  testWidgets('search marks category as selected and calls onSearch', (
    tester,
  ) async {
    DTFilterCategory? searched;
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(onSearch: (_, category) => searched = category),
      ),
    );

    await tester.tap(find.text('Search').first);
    await tester.pump();

    expect(searched, isA<HomesCategory>());
    expect(DTFilters.store.state.selectedCategory(), isA<HomesCategory>());
  });

  testWidgets('search button label ignores the number of active filters', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: DTFiltersScreen(onSearch: (_, __) {})),
    );
    expect(find.text('Search'), findsWidgets);

    const SizeType().updateSelected(const HomesCategory(), .large);
    await tester.pump();
    expect(find.text('Search'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('search button shows the results count on every change', (
    tester,
  ) async {
    final requested = <List<String>>[];
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(
          categories: const [HomesCategory()],
          resultsCount: (category) async {
            requested.add(category.selectedFilterValues());
            return 10 - requested.length;
          },
          onSearch: (_, __) {},
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump();
    expect(find.text('Show 9 results'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    const category = HomesCategory();
    const SizeType().updateSelected(category, .large);
    await tester.pump();
    const ExtrasType().toggle(category, .wifi, isSelected: true);
    await tester.pump();
    expect(find.text('Show 9 results'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Show 8 results'), findsOneWidget);
    expect(requested, [
      <String>[],
      ['Homes', 'Large', 'wifi'],
    ]);
  });

  testWidgets('search button ignores stale and failed results counts', (
    tester,
  ) async {
    final responses = <Completer<int>>[];
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(
          categories: const [HomesCategory()],
          resultsCountDebounce: Duration.zero,
          resultsCount: (_) {
            responses.add(Completer<int>());
            return responses.last.future;
          },
          onSearch: (_, __) {},
        ),
      ),
    );

    const SizeType().updateSelected(const HomesCategory(), .large);
    await tester.pump();
    responses[1].complete(1);
    responses[0].complete(50);
    await tester.pump();
    expect(find.text('Show 1 result'), findsOneWidget);

    const SizeType().updateSelected(const HomesCategory(), .small);
    await tester.pump();
    responses[2].completeError(Exception('offline'));
    await tester.pump();
    expect(find.text('Search'), findsOneWidget);
  });

  testWidgets('dropdown shows the newly selected value', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: DTFiltersScreen(onSearch: (_, __) {})),
    );

    await tester.tap(find.text('Any').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large').last);
    await tester.pumpAndSettle();

    expect(
      _stored<HomesCategory>()?.valueOf(SizeType.sizeKey),
      SizeOption.large,
    );
    expect(find.text('Large'), findsOneWidget);
  });

  test('search and single choice values are stored in their own fields', () {
    const category = PeopleCategory();
    const SizeType().updateSelected(category, .small);
    const QueryType().updateSelected(category, 'John');

    final stored = _stored<PeopleCategory>();
    expect(stored?.valueOf(SizeType.sizeKey), SizeOption.small);
    expect(stored?.valueOf(QueryType.queryKey), 'John');
    expect(category.selectedFilterValues(), ['People', 'John', 'Small']);
  });

  test('typed text alone makes the category non default', () {
    const category = PeopleCategory();
    expect(category.areChildrenInDefaultState(), isTrue);

    const QueryType().updateSelected(category, 'John');
    expect(category.areChildrenInDefaultState(), isFalse);

    const QueryType().updateSelected(category, '  ');
    expect(category.areChildrenInDefaultState(), isTrue);
  });

  testWidgets('search field updates the store and is cleared on reset', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: DTFiltersScreen(onSearch: (_, __) {})),
    );
    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();
    expect(find.text('Query'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'John');
    await tester.pump();
    expect(_stored<PeopleCategory>()?.valueOf(QueryType.queryKey), 'John');

    const PeopleCategory().resetChildren();
    await tester.pump();
    expect(find.text('John'), findsNothing);
  });

  test('range is stored until it equals the bounds', () {
    const category = HomesCategory();
    const range = PriceType();

    range.updateSelected(category, DTFilterRange(min: 10, max: 100000));
    expect(
      _stored<HomesCategory>()?.valueOf(PriceType.priceKey),
      DTFilterRange(min: 10, max: 100000),
    );
    expect(category.selectedFilterValues(), ['Homes', 'min: \$ 10']);

    range.updateSelected(category, DTFilterRange(min: 0, max: 100000));
    expect(_stored<HomesCategory>()?.valueOf(PriceType.priceKey), isNull);
    expect(category.areChildrenInDefaultState(), isTrue);
  });

  test('range rejects a min above the max', () {
    expect(() => DTFilterRange(min: 10, max: 5), throwsArgumentError);
  });

  test('options are toggled without duplicates', () {
    const category = RoomsCategory();
    const rules = RulesType();

    rules.toggle(category, .pets, isSelected: true);
    rules.toggle(category, .pets, isSelected: true);
    rules.toggle(category, .smoking, isSelected: true);
    expect(_stored<RoomsCategory>()?.valueOf(RulesType.rulesKey), {
      RuleOption.pets,
      RuleOption.smoking,
    });

    rules.toggle(category, .pets, isSelected: false);
    rules.toggle(category, .smoking, isSelected: false);
    expect(_stored<RoomsCategory>()?.valueOf(RulesType.rulesKey), isNull);
    expect(category.areChildrenInDefaultState(), isTrue);
  });

  test('showLessOptions returns every option when there are few', () {
    expect(const RulesType().showLessOptions, hasLength(2));
    expect(const ExtrasType().showLessOptions, hasLength(3));
  });

  test('a category ignores filters it does not list', () {
    const SizeType().updateSelected(const LandsCategory(), .large);

    expect(_stored<LandsCategory>()?.valueOf(SizeType.sizeKey), isNull);
  });

  testWidgets('a custom category works with its own filters', (tester) async {
    DTFilters.configure(
      DTDefaultFiltersStore(
        DTFiltersState(categories: const [_FoodCategory()]),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: DTFiltersScreen(onSearch: (_, __) {})),
    );

    expect(find.byType(TabBar), findsNothing);
    await tester.tap(find.text('vegan'));
    await tester.pump();

    expect(_stored<_FoodCategory>()?.valueOf(_FoodTypes.foodTypesKey), {
      _FoodType.vegan,
    });
    expect(const _FoodCategory().selectedFilterValues(), ['Food', 'vegan']);

    const _FoodCategory().resetChildren();
    expect(const _FoodCategory().areChildrenInDefaultState(), isTrue);
  });

  test('reducer returns a new state and leaves the previous one untouched', () {
    final prev = DTFiltersState(categories: testCategories);
    final next = filtersReducer(
      prev,
      const SizeType().updateAction(const HomesCategory(), .large),
    );

    expect(next, isNot(same(prev)));
    expect(prev.categoryOf<HomesCategory>()?.valueOf(SizeType.sizeKey), isNull);
    expect(
      next.categoryOf<HomesCategory>()?.valueOf(SizeType.sizeKey),
      SizeOption.large,
    );
    expect(
      next.categoryOf<RoomsCategory>(),
      same(prev.categoryOf<RoomsCategory>()),
    );
    expect(filtersReducer(next, Object()), same(next));
  });

  test('selecting a category deselects the others', () {
    DTFilters.store.dispatch(DTSetAsSelectedCategoryAction(HomesCategory()));
    DTFilters.store.dispatch(DTSetAsSelectedCategoryAction(RoomsCategory()));

    final state = DTFilters.store.state;
    expect(state.categoryOf<HomesCategory>()?.isSelected, isFalse);
    expect(state.categoryOf<RoomsCategory>()?.isSelected, isTrue);
    expect(state.selectedCategory(), isA<RoomsCategory>());
  });

  testWidgets('shows tabs for the stored categories', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: DTFiltersScreen(onSearch: (_, __) {})),
    );

    expect(find.byType(TabBar), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(4));
  });

  testWidgets('single category shows one screen without tabs', (tester) async {
    DTFilters.configure(
      DTDefaultFiltersStore(
        DTFiltersState(categories: const [SingleCategory()]),
      ),
    );
    DTFilterCategory? searched;
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(
          categories: const [SingleCategory()],
          onSearch: (_, category) => searched = category,
        ),
      ),
    );

    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Clear all'), findsNothing);

    const SizeType().updateSelected(const SingleCategory(), .large);
    await tester.pump();
    expect(find.text('Clear all'), findsOneWidget);

    await tester.tap(find.text('Clear all'));
    await tester.pump();
    expect(_stored<SingleCategory>()?.valueOf(SizeType.sizeKey), isNull);
    expect(find.text('Clear all'), findsNothing);

    await tester.tap(find.text('Search'));
    expect(searched, isA<SingleCategory>());
  });

  testWidgets('passed categories are shown as tabs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(
          categories: const [HomesCategory(), RoomsCategory()],
          onSearch: (_, __) {},
        ),
      ),
    );

    expect(find.byType(Tab), findsNWidgets(2));
    expect(find.text('Homes'), findsOneWidget);
    expect(find.text('Rooms'), findsOneWidget);
  });

  testWidgets('no categories shows the empty view', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(categories: const [], onSearch: (_, __) {}),
      ),
    );

    expect(find.byType(DTFiltersEmptyView), findsOneWidget);
  });

  testWidgets('range bounds and value labels come from the filter type', (
    tester,
  ) async {
    DTFilters.configure(
      DTDefaultFiltersStore(DTFiltersState(categories: const [EuroCategory()])),
    );
    await tester.pumpWidget(
      MaterialApp(home: DTFiltersScreen(onSearch: (_, __) {})),
    );

    expect(find.text('Price'), findsOneWidget);
    expect(find.text('€ 100'), findsOneWidget);
    expect(find.text('€ 900'), findsOneWidget);
    expect(const EuroCategory().areChildrenInDefaultState(), isTrue);
  });

  testWidgets('single slider shows one thumb and stores the dragged value', (
    tester,
  ) async {
    DTFilters.configure(
      DTDefaultFiltersStore(
        DTFiltersState(categories: const [TripsCategory()]),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: DTFiltersScreen(onSearch: (_, __) {})),
    );

    expect(find.byType(DTSingleSliderField), findsOneWidget);
    expect(find.byType(RangeSlider), findsNothing);
    expect(find.text('Distance'), findsOneWidget);
    expect(find.text('50 km'), findsOneWidget);
    expect(const TripsCategory().areChildrenInDefaultState(), isTrue);

    await tester.tap(find.byType(Slider));
    await tester.pump();

    expect(find.text('25 km'), findsOneWidget);
    expect(_stored<TripsCategory>()?.valueOf(DistanceType.distanceKey), 25);
    expect(const TripsCategory().selectedFilterValues(), ['Trips', '25 km']);
  });

  test('single value is stored until it equals the default', () {
    const category = TripsCategory();
    DTFilters.configure(
      DTDefaultFiltersStore(DTFiltersState(categories: const [category])),
    );

    const DistanceType().updateSelected(category, 10);
    expect(_stored<TripsCategory>()?.valueOf(DistanceType.distanceKey), 10);

    const DistanceType().updateSelected(category, 50);
    expect(_stored<TripsCategory>()?.valueOf(DistanceType.distanceKey), isNull);
    expect(category.areChildrenInDefaultState(), isTrue);
  });

  testWidgets('screen shows the passed localizations', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(
          categories: const [HomesCategory()],
          localizations: const _BgFiltersLocalizations(),
          onSearch: (_, __) {},
        ),
      ),
    );

    expect(find.text('Филтри'), findsOneWidget);
    expect(find.text('Търси'), findsOneWidget);
    expect(find.text('Покажи още'), findsOneWidget);
  });

  testWidgets('scope localizes the screen and the empty view', (tester) async {
    await tester.pumpWidget(
      DTFiltersLocalizationsScope(
        localizations: const _BgFiltersLocalizations(),
        child: MaterialApp(
          home: DTFiltersScreen(categories: const [], onSearch: (_, __) {}),
        ),
      ),
    );

    expect(find.text('Филтри'), findsOneWidget);
    expect(find.text('Няма резултати'), findsOneWidget);
  });

  test('selected filter values use the passed localizations', () {
    const category = HomesCategory();
    const PriceType().updateSelected(
      category,
      DTFilterRange(min: 10, max: 100000),
    );

    expect(category.selectedFilterValues(const _BgFiltersLocalizations()), [
      'Homes',
      'мин: \$ 10',
    ]);
    expect(category.selectedFilterValues(), ['Homes', 'min: \$ 10']);
  });

  testWidgets('empty view reload calls onReload and hides without it', (
    tester,
  ) async {
    var reloads = 0;
    await tester.pumpWidget(
      MaterialApp(home: DTFiltersEmptyView(onReload: () async => reloads++)),
    );
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pump();
    expect(reloads, 1);

    await tester.pumpWidget(const MaterialApp(home: DTFiltersEmptyView()));
    expect(find.byIcon(Icons.refresh), findsNothing);
  });
}

T? _stored<T extends DTFilterCategory>() =>
    DTFilters.store.state.categoryOf<T>();

enum _FoodType { vegan, italian }

class _FoodTypes extends DTFilterMultipleChoiceSelectableType<_FoodType> {
  const _FoodTypes();

  static const foodTypesKey = DTFilterKey<Set<_FoodType>>('foodTypes');

  @override
  DTFilterKey<Set<_FoodType>> get key => foodTypesKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Food types';

  @override
  List<_FoodType> get options => _FoodType.values;

  @override
  String optionLabel(_FoodType option, DTFiltersLocalizations localizations) =>
      option.name;
}

class _FoodCategory extends DTFilterCategory {
  const _FoodCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Food';

  @override
  _FoodCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      _FoodCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [_FoodTypes(), PriceType()];
}

class _BgFiltersLocalizations extends DTFiltersLocalizations {
  const _BgFiltersLocalizations();

  @override
  String get filters => 'Филтри';

  @override
  String get search => 'Търси';

  @override
  String searchWithResults(int count) => 'Покажи $count';

  @override
  String get showMore => 'Покажи още';

  @override
  String get noResultsFound => 'Няма резултати';

  @override
  String get min => 'мин';
}
