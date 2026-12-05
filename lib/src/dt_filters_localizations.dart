import 'package:flutter/widgets.dart';

/// Texts of the filters, in English by default.
///
/// Extend it and override the texts to translate the filters, then pass the
/// instance to `DTFiltersScreen.localizations` or to a
/// [DTFiltersLocalizationsScope] above the widgets that show filters.
///
/// ```dart
/// class BgFiltersLocalizations extends DTFiltersLocalizations {
///   const BgFiltersLocalizations();
///
///   @override
///   String get filters => 'Филтри';
/// }
/// ```
class DTFiltersLocalizations {
  const DTFiltersLocalizations();

  /// Closest [DTFiltersLocalizationsScope] value, or the English defaults.
  static DTFiltersLocalizations of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<DTFiltersLocalizationsScope>()
          ?.localizations ??
      const DTFiltersLocalizations();

  // ----------------- Screen -----------------
  String get filters => 'Filters';
  String get clearAll => 'Clear all';
  String get search => 'Search';
  String searchWithResults(int count) =>
      'Show $count ${count == 1 ? 'result' : 'results'}';
  String get showMore => 'Show More';
  String get showLess => 'Show Less';
  String get noResultsFound => 'No results found';
  String get pleaseTryAgain => 'Please try again';
  String get min => 'min';
  String get max => 'max';
}

/// Provides [DTFiltersLocalizations] to the filter widgets below it.
///
/// Place it above `MaterialApp` (or in its `builder`) to translate every
/// filters widget of the app, including texts from
/// `DTFilterCategory.selectedFilterValues`.
class DTFiltersLocalizationsScope extends InheritedWidget {
  const DTFiltersLocalizationsScope({
    super.key,
    required this.localizations,
    required super.child,
  });

  final DTFiltersLocalizations localizations;

  @override
  bool updateShouldNotify(DTFiltersLocalizationsScope oldWidget) =>
      localizations != oldWidget.localizations;
}
