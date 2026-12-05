import 'package:flutter/widgets.dart';
import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';
import 'package:dt_filters/src/store/dt_filters_store.dart';
import 'package:dt_filters/src/widgets/dt_checkbox_picker_fields.dart';
import 'package:dt_filters/src/widgets/dt_drop_down_field.dart';
import 'package:dt_filters/src/widgets/dt_filters_button.dart';
import 'package:dt_filters/src/widgets/dt_filters_empty_view.dart';
import 'package:dt_filters/src/widgets/dt_filters_search_button.dart';
import 'package:dt_filters/src/widgets/dt_search_text_field.dart';
import 'package:dt_filters/src/widgets/dt_slider_field.dart';

/// Factories of the widgets shown by the filters screen.
///
/// The screen resolves each factory from [DTFilters.locator] and falls back to
/// the default widget when none is registered. To change a widget, extend it,
/// override `build` (or `createState` for stateful widgets) and register the
/// constructor of the subclass:
///
/// ```dart
/// class BrandFiltersButton extends DTFiltersButton {
///   const BrandFiltersButton({
///     super.key,
///     required super.textLabel,
///     required super.onPressed,
///     super.type,
///     super.isLoading,
///   });
///
///   @override
///   Widget build(BuildContext context) => FilledButton(
///     onPressed: onPressed,
///     child: Text(textLabel),
///   );
/// }
///
/// GetIt.I.registerSingleton<DTFiltersButtonFactory>(BrandFiltersButton.new);
/// ```
typedef DTFiltersButtonFactory =
    DTFiltersButton Function({
      Key? key,
      required String textLabel,
      required VoidCallback onPressed,
      DTFiltersButtonType type,
      bool isLoading,
    });

/// Factory of the [DTFiltersSearchButton], see [DTFiltersButtonFactory].
typedef DTFiltersSearchButtonFactory =
    DTFiltersSearchButton Function({
      Key? key,
      required DTFilterCategory category,
      required DTFiltersLocalizations localizations,
      required VoidCallback onPressed,
      DTFiltersResultsCountCallback? resultsCount,
      Duration debounce,
    });

/// Factory of the [DTDropDownField], see [DTFiltersButtonFactory].
typedef DTDropDownFieldFactory =
    DTDropDownField Function({
      Key? key,
      required DTFilterSingleChoiceType<Enum> filterType,
      required DTFilterCategory category,
    });

/// Factory of the [DTRangeSliderField], see [DTFiltersButtonFactory].
typedef DTRangeSliderFieldFactory =
    DTRangeSliderField Function({
      Key? key,
      required DTFilterRangeType sliderType,
      required DTFilterCategory category,
    });

/// Factory of the [DTSingleSliderField], see [DTFiltersButtonFactory].
typedef DTSingleSliderFieldFactory =
    DTSingleSliderField Function({
      Key? key,
      required DTFilterValueType sliderType,
      required DTFilterCategory category,
    });

/// Factory of the [DTCheckboxPickerFields], see [DTFiltersButtonFactory].
typedef DTCheckboxPickerFieldsFactory =
    DTCheckboxPickerFields Function({
      Key? key,
      required DTFilterMultipleChoiceSelectableType<Enum> propertyTypes,
      required DTFilterCategory category,
    });

/// Factory of the [DTSearchTextField], see [DTFiltersButtonFactory].
typedef DTSearchTextFieldFactory =
    DTSearchTextField Function({
      Key? key,
      required DTFilterSearchType searchType,
      required DTFilterCategory category,
    });

/// Factory of the [DTFiltersEmptyView], see [DTFiltersButtonFactory].
typedef DTFiltersEmptyViewFactory =
    DTFiltersEmptyView Function({Key? key, Future<void> Function()? onReload});

/// Factories registered in [DTFilters.locator], or the default widgets.
abstract final class DTFiltersWidgets {
  static T _resolve<T extends Object>(T fallback) {
    final locator = DTFilters.locator;
    return locator.isRegistered<T>() ? locator<T>() : fallback;
  }

  static DTFiltersButtonFactory get button =>
      _resolve<DTFiltersButtonFactory>(DTFiltersButton.new);

  static DTFiltersSearchButtonFactory get searchButton =>
      _resolve<DTFiltersSearchButtonFactory>(DTFiltersSearchButton.new);

  static DTDropDownFieldFactory get dropDownField =>
      _resolve<DTDropDownFieldFactory>(DTDropDownField.new);

  static DTRangeSliderFieldFactory get rangeSliderField =>
      _resolve<DTRangeSliderFieldFactory>(DTRangeSliderField.new);

  static DTSingleSliderFieldFactory get singleSliderField =>
      _resolve<DTSingleSliderFieldFactory>(DTSingleSliderField.new);

  static DTCheckboxPickerFieldsFactory get checkboxPickerFields =>
      _resolve<DTCheckboxPickerFieldsFactory>(DTCheckboxPickerFields.new);

  static DTSearchTextFieldFactory get searchTextField =>
      _resolve<DTSearchTextFieldFactory>(DTSearchTextField.new);

  static DTFiltersEmptyViewFactory get emptyView =>
      _resolve<DTFiltersEmptyViewFactory>(DTFiltersEmptyView.new);
}
