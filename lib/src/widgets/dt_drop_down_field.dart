import 'package:flutter/material.dart';
import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/dt_filters_widgets.dart';
import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';

/// Dropdown of a [DTFilterSingleChoiceType], the selected value is read from
/// the store on every build.
///
/// Extend it to change its look, see [DTDropDownFieldFactory].
class DTDropDownField extends StatelessWidget {
  const DTDropDownField({
    super.key,
    required this.filterType,
    required this.category,
  });

  final DTFilterCategory category;
  final DTFilterSingleChoiceType<Enum> filterType;

  @override
  Widget build(BuildContext context) {
    final localizations = DTFiltersLocalizations.of(context);
    return Padding(
      padding: const .only(top: 4, bottom: 4),
      child: InputDecorator(
        decoration: InputDecoration(labelText: filterType.title(localizations)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<Enum>(
            value: filterType.selected(category),
            isDense: true,
            onChanged: (option) {
              if (option == null) return;
              filterType.updateSelected(category, option);
            },
            items: [
              for (final option in filterType.options)
                DropdownMenuItem<Enum>(
                  key: ValueKey(option),
                  value: option,
                  child: Text(filterType.optionLabel(option, localizations)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
