import 'package:dt_filters/dt_filters.dart';

/// Categories injected into the store by the tests, as an app would do.
const testCategories = <DTFilterCategory>[
  HomesCategory(),
  RoomsCategory(),
  LandsCategory(),
  PeopleCategory(),
];

enum SizeOption { any, small, large }

class SizeType extends DTFilterSingleChoiceType<SizeOption> {
  const SizeType();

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

enum ExtraOption { wifi, parking, pool, garden }

class ExtrasType extends DTFilterMultipleChoiceSelectableType<ExtraOption> {
  const ExtrasType();

  @override
  String title(DTFiltersLocalizations localizations) => 'Extras';

  @override
  List<ExtraOption> get options => ExtraOption.values;

  @override
  String optionLabel(
    ExtraOption option,
    DTFiltersLocalizations localizations,
  ) => option.name;
}

enum RuleOption { pets, smoking }

class RulesType extends DTFilterMultipleChoiceSelectableType<RuleOption> {
  const RulesType();

  @override
  String title(DTFiltersLocalizations localizations) => 'Rules';

  @override
  List<RuleOption> get options => RuleOption.values;

  @override
  String optionLabel(RuleOption option, DTFiltersLocalizations localizations) =>
      option.name;
}

class PriceType extends DTFilterRangeType {
  const PriceType({this.min = 0, this.max = 100000, this.symbol = '\$'});

  final double min;
  final double max;
  final String symbol;

  @override
  String title(DTFiltersLocalizations localizations) => 'Price';

  @override
  DTFilterRange get bounds => DTFilterRange(min: min, max: max);

  @override
  String valueLabel(double value) => '$symbol ${value.toInt()}';
}

class DistanceType extends DTFilterValueType {
  const DistanceType();

  @override
  String title(DTFiltersLocalizations localizations) => 'Distance';

  @override
  DTFilterRange get bounds => DTFilterRange(min: 0, max: 50);

  @override
  double get defaultValue => 50;

  @override
  String valueLabel(double value) => '${value.toInt()} km';
}

class QueryType extends DTFilterSearchType {
  const QueryType();

  @override
  String title(DTFiltersLocalizations localizations) => 'Query';

  @override
  String hint(DTFiltersLocalizations localizations) => 'Type a name';
}

class HomesCategory extends DTFilterCategory {
  const HomesCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Homes';

  @override
  HomesCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      HomesCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [
    SizeType(),
    PriceType(),
    ExtrasType(),
  ];
}

class RoomsCategory extends DTFilterCategory {
  const RoomsCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Rooms';

  @override
  RoomsCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      RoomsCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [
    SizeType(),
    PriceType(),
    RulesType(),
    ExtrasType(),
  ];
}

class LandsCategory extends DTFilterCategory {
  const LandsCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Lands';

  @override
  LandsCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      LandsCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [PriceType()];
}

class PeopleCategory extends DTFilterCategory {
  const PeopleCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'People';

  @override
  PeopleCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      PeopleCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [QueryType(), SizeType()];
}

/// Always selected category, shown alone.
class SingleCategory extends DTFilterCategory {
  const SingleCategory({super.values}) : super(isSelected: true);

  @override
  String title(DTFiltersLocalizations localizations) => localizations.filters;

  @override
  SingleCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      SingleCategory(values: values ?? this.values);

  @override
  List<DTFilterType> generateChildren() => const [SizeType(), ExtrasType()];
}

/// Category with its own price bounds and currency.
class EuroCategory extends DTFilterCategory {
  const EuroCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Euro';

  @override
  EuroCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      EuroCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [
    PriceType(min: 100, max: 900, symbol: '€'),
  ];
}

/// Category with a single value slider.
class TripsCategory extends DTFilterCategory {
  const TripsCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) => 'Trips';

  @override
  TripsCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      TripsCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [DistanceType()];
}
