import 'package:flutter/material.dart';
import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/constants/dt_styles.dart';
import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';
import 'package:dt_filters/src/dt_filters_widgets.dart';

/// Checkboxes of a [DTFilterMultipleChoiceSelectableType].
///
/// Extend it with a [DTCheckboxPickerFieldsState] subclass to change its look,
/// see [DTCheckboxPickerFieldsFactory].
class DTCheckboxPickerFields extends StatefulWidget {
  const DTCheckboxPickerFields({
    super.key,
    required this.propertyTypes,
    required this.category,
  });

  final DTFilterCategory category;
  final DTFilterMultipleChoiceSelectableType<Enum> propertyTypes;

  @override
  State<DTCheckboxPickerFields> createState() => DTCheckboxPickerFieldsState();
}

class DTCheckboxPickerFieldsState extends State<DTCheckboxPickerFields> {
  bool _isExpanded = false;

  /// Whether every option is shown, or only the first ones.
  @protected
  bool get isExpanded => _isExpanded;

  @protected
  void toggleExpanded() {
    setState(() => _isExpanded = !_isExpanded);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = DTFiltersLocalizations.of(context);
    final filterType = widget.propertyTypes;
    final picked = filterType.selected(widget.category);
    final isShowMoreNeeded =
        filterType.options.length >
        DTFilterMultipleChoiceSelectableType.showLessCount;
    final visibleOptions = _isExpanded || !isShowMoreNeeded
        ? filterType.options
        : filterType.showLessOptions;

    return Column(
      children: <Widget>[
        Padding(
          padding: const .only(top: 16),
          child: Container(
            alignment: .centerLeft,
            padding: edgeInsetsScreenPadding,
            child: Text(
              filterType.title(localizations),
              style: filtersGreyStyle,
            ),
          ),
        ),
        Column(
          children: visibleOptions.map((option) {
            return Container(
              padding: const .only(left: 4),
              child: CheckboxListTile(
                value: picked.contains(option),
                onChanged: (value) => filterType.toggle(
                  widget.category,
                  option,
                  isSelected: value ?? false,
                ),
                title: Text(filterType.optionLabel(option, localizations)),
                controlAffinity: .trailing,
              ),
            );
          }).toList(),
        ),
        Container(
          width: MediaQuery.of(context).size.width,
          padding: const .only(
            bottom: 16,
            left: screenPadding,
            right: screenPadding,
          ),
          child: isShowMoreNeeded
              ? DTFiltersWidgets.button(
                  textLabel: _isExpanded
                      ? localizations.showLess
                      : localizations.showMore,
                  onPressed: toggleExpanded,
                  type: .tertiary,
                )
              : Container(),
        ),
        Padding(
          padding: const .only(left: screenPadding, right: screenPadding),
          child: Divider(
            color: Theme.of(context)
                .colorScheme
                .onSurface, // TODO: check the value it was onBackground;
            height: 0.5,
          ),
        ),
      ],
    );
  }
}
