import 'package:dt_filters/dt_filters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../example/lib/main.dart' as example;

void main() {
  late GetIt locator;

  setUp(() {
    locator = GetIt.asNewInstance();
    DTFilters.configure(
      DTDefaultFiltersStore(
        DTFiltersState(categories: example.exampleCategories),
      ),
      locator: locator,
    );
  });

  tearDown(() => locator.reset());

  testWidgets('example tabs keep independent selections and search them', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: example.FiltersExample()));

    await _open(tester, 'Food and drinks');
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Drinks'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _open(tester, 'All categories');
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Drinks'), findsOneWidget);
    expect(find.text('Restaurants'), findsOneWidget);

    await tester.tap(find.text('vegan'));
    await tester.pumpAndSettle();
    expect(
      DTFilters.store.state.categoryOf<example.FoodCategory>()!.valueOf(
        example.FoodTypes.foodTypesKey,
      ),
      {example.FoodType.vegan},
    );

    await tester.tap(find.text('Drinks'));
    await tester.pumpAndSettle();
    expect(tester.widget<RangeSlider>(find.byType(RangeSlider)).max, 30);
    await tester.tap(find.text('Any drink'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tea').last);
    await tester.pumpAndSettle();
    expect(
      DTFilters.store.state.categoryOf<example.DrinksCategory>()!.valueOf(
        example.DrinkTypes.drinkKey,
      ),
      example.DrinkType.tea,
    );

    await tester.tap(find.text('Restaurants'));
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 50);
    await tester.enterText(find.byType(TextField), 'Bistro');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search'));
    await tester.pump();
    expect(find.text('Restaurants · Bistro'), findsOneWidget);
    expect(
      DTFilters.store.state.selectedCategory(),
      isA<example.RestaurantsCategory>(),
    );
    expect(
      DTFilters.store.state.categoryOf<example.FoodCategory>()!.valueOf(
        example.FoodTypes.foodTypesKey,
      ),
      {example.FoodType.vegan},
    );
    expect(
      DTFilters.store.state.categoryOf<example.RestaurantsCategory>()!.valueOf(
        example.FoodTypes.foodTypesKey,
      ),
      isNull,
    );
  });

  testWidgets('search without filters describes the selected category', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: example.FiltersExample()));
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    expect(find.byType(TabBar), findsNothing);
    await tester.tap(find.text('Search'));
    await tester.pump();

    expect(find.text('Food: all results'), findsOneWidget);
    expect(
      DTFilters.store.state.selectedCategory(),
      isA<example.FoodCategory>(),
    );
  });

  testWidgets('single and multiple category screens share selections', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: example.FiltersExample()));
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('vegan'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _open(tester, 'Food and drinks');

    expect(find.byType(TabBar), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Drinks'), findsOneWidget);
    expect(find.text('Restaurants'), findsNothing);
    expect(
      DTFilters.store.state.categoryOf<example.FoodCategory>()!.valueOf(
        example.FoodTypes.foodTypesKey,
      ),
      {example.FoodType.vegan},
    );
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);
  });

  testWidgets('each single category tile opens the expected filters', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: example.FiltersExample()));
    await tester.tap(find.text('Drinks'));
    await tester.pumpAndSettle();
    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Any drink'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restaurants'));
    await tester.pumpAndSettle();
    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Restaurant name'), findsOneWidget);
    expect(find.text('Maximum distance'), findsOneWidget);
  });

  testWidgets('hotels show every filter type and collapse long lists', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: example.FiltersExample()));
    await _open(tester, 'Hotels');

    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Hotel name'), findsOneWidget);
    expect(find.text('Any rating'), findsOneWidget);
    expect(find.text('Free Wi-Fi'), findsOneWidget);
    expect(find.text('Gym'), findsNothing);

    await tester.tap(find.text('Show More'));
    await tester.pumpAndSettle();
    final filtersList = find
        .descendant(
          of: find.descendant(
            of: find.byType(DTFiltersScreen),
            matching: find.byType(ListView),
          ),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Pet friendly'),
      100,
      scrollable: filtersList,
    );
    await tester.ensureVisible(find.text('Pet friendly'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pet friendly'));
    await tester.pumpAndSettle();
    expect(
      DTFilters.store.state.categoryOf<example.HotelsCategory>()!.valueOf(
        example.Amenities.amenitiesKey,
      ),
      {example.Amenity.petFriendly},
    );

    await tester.scrollUntilVisible(
      find.text('From city center'),
      100,
      scrollable: filtersList,
    );
    expect(find.byType(RangeSlider), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
  });

  testWidgets('events keep two search fields apart', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: example.FiltersExample()));
    await _open(tester, 'Events');

    await tester.enterText(find.byType(TextField).at(0), 'Miles');
    await tester.enterText(find.byType(TextField).at(1), 'Arena');
    await tester.pumpAndSettle();

    final events = DTFilters.store.state.categoryOf<example.EventsCategory>()!;
    expect(events.valueOf(example.ArtistName.artistKey), 'Miles');
    expect(events.valueOf(example.VenueName.venueKey), 'Arena');
    expect(events.valueOf(example.MinimumRating.ratingKey), isNull);
  });
}

Future<void> _open(WidgetTester tester, String title) async {
  await tester.scrollUntilVisible(find.text(title), 100);
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}
