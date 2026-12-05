import 'package:dt_filters/dt_filters.dart';
import 'package:flutter/material.dart';

void main() {
  DTFilters.configure(
    DTDefaultFiltersStore(DTFiltersState(categories: const [FoodCategory()])),
  );
  runApp(const MaterialApp(home: FiltersExample()));
}

class FiltersExample extends StatelessWidget {
  const FiltersExample({super.key});

  @override
  Widget build(BuildContext context) => DTFiltersScreen(
    onSearch: (context, category) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${category.selectedFilterValues()}')),
    ),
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
  const PriceTypes();

  static const priceKey = DTFilterKey<DTFilterRange>('price');

  @override
  DTFilterKey<DTFilterRange> get key => priceKey;

  @override
  String title(DTFiltersLocalizations localizations) => 'Price';

  @override
  DTFilterRange get bounds => DTFilterRange(min: 0, max: 100);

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
