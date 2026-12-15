import 'package:dt_filters/dt_filters.dart';
import 'package:flutter/material.dart';

void main() {
  DTFilters.configure(
    DTDefaultFiltersStore(DTFiltersState(categories: exampleCategories)),
  );
  runApp(const MaterialApp(home: FiltersExample()));
}

const exampleCategories = <DTFilterCategory>[
  FoodCategory(),
  DrinksCategory(),
  RestaurantsCategory(),
  HotelsCategory(),
  EventsCategory(),
];

class _Demo {
  const _Demo(this.title, this.subtitle, this.categories);

  final String title;
  final String subtitle;
  final List<DTFilterCategory> categories;
}

const _singleDemos = [
  _Demo('Food', 'Checkboxes and a price range', [FoodCategory()]),
  _Demo('Drinks', 'Dropdown and a price range', [DrinksCategory()]),
  _Demo('Restaurants', 'Search, distance slider and checkboxes', [
    RestaurantsCategory(),
  ]),
  _Demo('Hotels', 'Every filter type, long list with "Show More"', [
    HotelsCategory(),
  ]),
  _Demo('Events', 'Two search fields, checkbox lists and a rating', [
    EventsCategory(),
  ]),
];

const _multipleDemos = [
  _Demo('Food and drinks', 'Two tabs', [FoodCategory(), DrinksCategory()]),
  _Demo('Travel', 'Hotels, restaurants and events', [
    HotelsCategory(),
    RestaurantsCategory(),
    EventsCategory(),
  ]),
  _Demo('All categories', 'Every category as a tab', exampleCategories),
];

class FiltersExample extends StatelessWidget {
  const FiltersExample({super.key});

  void _openFilters(BuildContext context, List<DTFilterCategory> categories) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DTFiltersScreen(
          categories: categories,
          onSearch: (context, category) {
            final localizations = DTFiltersLocalizations.of(context);
            final values = category.selectedFilterValues(localizations);
            final summary = values.isEmpty
                ? '${category.title(localizations)}: all results'
                : values.join(' · ');
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(summary)));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Filter examples')),
    body: ListView(
      children: [
        _header(context, 'Single category'),
        for (final demo in _singleDemos) _tile(context, demo),
        _header(context, 'Multiple categories'),
        for (final demo in _multipleDemos) _tile(context, demo),
      ],
    ),
  );

  Widget _header(BuildContext context, String title) => Padding(
    padding: const .fromLTRB(16, 24, 16, 8),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );

  Widget _tile(BuildContext context, _Demo demo) => ListTile(
    title: Text(demo.title),
    subtitle: Text(demo.subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => _openFilters(context, demo.categories),
  );
}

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
      option.name;
}

class PriceTypes extends DTFilterRangeType {
  const PriceTypes({this.max = 100});

  static const priceKey = DTFilterKey<DTFilterRange>('price');

  final double max;

  @override
  DTFilterKey<DTFilterRange> get key => priceKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Price';

  @override
  DTFilterRange get bounds => DTFilterRange(min: 0, max: max);

  @override
  String valueLabel(double value) => '€ ${value.toInt()}';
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

enum DrinkType { any, coffee, tea, juice }

class DrinkTypes extends DTFilterSingleChoiceType<DrinkType> {
  const DrinkTypes();

  static const drinkKey = DTFilterKey<DrinkType>('drink');

  @override
  DTFilterKey<DrinkType> get key => drinkKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Drink';

  @override
  DrinkType get defaultValue => .any;

  @override
  List<DrinkType> get options => DrinkType.values;

  @override
  String optionLabel(DrinkType option, DTFiltersLocalizations localizations) =>
      switch (option) {
        .any => 'Any drink',
        .coffee => 'Coffee',
        .tea => 'Tea',
        .juice => 'Juice',
      };
}

class DrinksCategory extends DTFilterCategory {
  const DrinksCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Drinks';

  @override
  DrinksCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      DrinksCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [
    DrinkTypes(),
    PriceTypes(max: 30),
  ];
}

class RestaurantName extends DTFilterSearchType {
  const RestaurantName();

  static const nameKey = DTFilterKey<String>('restaurantName');

  @override
  DTFilterKey<String> get key => nameKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Restaurant name';

  @override
  String hint(DTFiltersLocalizations localizations) => 'Search by name';
}

class Distance extends DTFilterValueType {
  const Distance();

  static const distanceKey = DTFilterKey<double>('distance');

  @override
  DTFilterKey<double> get key => distanceKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Maximum distance';

  @override
  DTFilterRange get bounds => DTFilterRange(min: 0, max: 50);

  @override
  double get defaultValue => bounds.max;

  @override
  String valueLabel(double value) => '${value.toInt()} km';
}

class RestaurantsCategory extends DTFilterCategory {
  const RestaurantsCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Restaurants';

  @override
  RestaurantsCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      RestaurantsCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [
    RestaurantName(),
    Distance(),
    FoodTypes(),
  ];
}

class HotelName extends DTFilterSearchType {
  const HotelName();

  static const nameKey = DTFilterKey<String>('hotelName');

  @override
  DTFilterKey<String> get key => nameKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Hotel name';

  @override
  String hint(DTFiltersLocalizations localizations) => 'e.g. Grand Hotel';
}

enum HotelStars { any, three, four, five }

class HotelStarsType extends DTFilterSingleChoiceType<HotelStars> {
  const HotelStarsType();

  static const starsKey = DTFilterKey<HotelStars>('hotelStars');

  @override
  DTFilterKey<HotelStars> get key => starsKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Stars';

  @override
  HotelStars get defaultValue => .any;

  @override
  List<HotelStars> get options => HotelStars.values;

  @override
  String optionLabel(HotelStars option, DTFiltersLocalizations localizations) =>
      switch (option) {
        .any => 'Any rating',
        .three => '3 stars and up',
        .four => '4 stars and up',
        .five => '5 stars',
      };
}

enum Amenity { wifi, parking, pool, gym, spa, breakfast, petFriendly }

class Amenities extends DTFilterMultipleChoiceSelectableType<Amenity> {
  const Amenities();

  static const amenitiesKey = DTFilterKey<Set<Amenity>>('amenities');

  @override
  DTFilterKey<Set<Amenity>> get key => amenitiesKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Amenities';

  @override
  List<Amenity> get options => Amenity.values;

  @override
  String optionLabel(Amenity option, DTFiltersLocalizations localizations) =>
      switch (option) {
        .wifi => 'Free Wi-Fi',
        .parking => 'Parking',
        .pool => 'Swimming pool',
        .gym => 'Gym',
        .spa => 'Spa',
        .breakfast => 'Breakfast included',
        .petFriendly => 'Pet friendly',
      };
}

class NightlyPrice extends DTFilterRangeType {
  const NightlyPrice();

  static const priceKey = DTFilterKey<DTFilterRange>('nightlyPrice');

  @override
  DTFilterKey<DTFilterRange> get key => priceKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Price per night';

  @override
  DTFilterRange get bounds => DTFilterRange(min: 20, max: 500);

  @override
  String valueLabel(double value) => '€ ${value.toInt()}';
}

class CenterDistance extends DTFilterValueType {
  const CenterDistance();

  static const distanceKey = DTFilterKey<double>('centerDistance');

  @override
  DTFilterKey<double> get key => distanceKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'From city center';

  @override
  DTFilterRange get bounds => DTFilterRange(min: 0, max: 20);

  @override
  double get defaultValue => bounds.max;

  @override
  String valueLabel(double value) => '${value.toInt()} km';
}

class HotelsCategory extends DTFilterCategory {
  const HotelsCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Hotels';

  @override
  HotelsCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      HotelsCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [
    HotelName(),
    HotelStarsType(),
    Amenities(),
    NightlyPrice(),
    CenterDistance(),
  ];
}

class ArtistName extends DTFilterSearchType {
  const ArtistName();

  static const artistKey = DTFilterKey<String>('artist');

  @override
  DTFilterKey<String> get key => artistKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Artist';

  @override
  String hint(DTFiltersLocalizations localizations) => 'Search by artist';
}

class VenueName extends DTFilterSearchType {
  const VenueName();

  static const venueKey = DTFilterKey<String>('venue');

  @override
  DTFilterKey<String> get key => venueKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Venue';

  @override
  String hint(DTFiltersLocalizations localizations) => 'Search by venue';
}

enum Genre { rock, jazz, pop, classical, electronic }

class Genres extends DTFilterMultipleChoiceSelectableType<Genre> {
  const Genres();

  static const genresKey = DTFilterKey<Set<Genre>>('genres');

  @override
  DTFilterKey<Set<Genre>> get key => genresKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Genres';

  @override
  List<Genre> get options => Genre.values;

  @override
  String optionLabel(Genre option, DTFiltersLocalizations localizations) =>
      switch (option) {
        .rock => 'Rock',
        .jazz => 'Jazz',
        .pop => 'Pop',
        .classical => 'Classical',
        .electronic => 'Electronic',
      };
}

enum EventDay { friday, saturday, sunday }

class EventDays extends DTFilterMultipleChoiceSelectableType<EventDay> {
  const EventDays();

  static const daysKey = DTFilterKey<Set<EventDay>>('eventDays');

  @override
  DTFilterKey<Set<EventDay>> get key => daysKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Days';

  @override
  List<EventDay> get options => EventDay.values;

  @override
  String optionLabel(EventDay option, DTFiltersLocalizations localizations) =>
      switch (option) {
        .friday => 'Friday',
        .saturday => 'Saturday',
        .sunday => 'Sunday',
      };
}

/// A slider whose default is the lowest value, unlike [Distance].
class MinimumRating extends DTFilterValueType {
  const MinimumRating();

  static const ratingKey = DTFilterKey<double>('minimumRating');

  @override
  DTFilterKey<double> get key => ratingKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Minimum rating';

  @override
  DTFilterRange get bounds => DTFilterRange(min: 0, max: 5);

  @override
  double get defaultValue => bounds.min;

  @override
  String valueLabel(double value) => '${value.toInt()} ★';
}

class EventsCategory extends DTFilterCategory {
  const EventsCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Events';

  @override
  EventsCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      EventsCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [
    ArtistName(),
    VenueName(),
    Genres(),
    EventDays(),
    MinimumRating(),
  ];
}
