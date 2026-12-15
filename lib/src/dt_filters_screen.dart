import 'package:flutter/material.dart';
import 'package:dt_filters/src/constants/dt_styles.dart';
import 'package:dt_filters/src/dt_filters_localizations.dart';
import 'package:dt_filters/src/models/category/dt_filter_category.dart';
import 'package:dt_filters/src/models/type/dt_view.dart';
import 'package:dt_filters/src/store/dt_filters_store.dart';
import 'package:dt_filters/src/dt_filters_widgets.dart';
import 'package:dt_filters/src/widgets/dt_filters_search_button.dart';

/// Called when the user presses the search button of a [DTFilterCategory].
typedef DTFiltersSearchCallback =
    void Function(BuildContext context, DTFilterCategory category);

class DTFiltersScreen extends StatefulWidget {
  const DTFiltersScreen({
    super.key,
    required this.onSearch,
    this.onReload,
    this.categories,
    this.localizations,
    this.resultsCount,
    this.resultsCountDebounce = const Duration(milliseconds: 300),
  });

  /// Invoked after the [DTFilterCategory] has been marked as selected.
  final DTFiltersSearchCallback onSearch;

  /// Number of results for the filters of the displayed category.
  ///
  /// Called when the category is shown and after every filter change, with
  /// the stored category holding all its selected values. The search button
  /// shows [DTFiltersLocalizations.searchWithResults] with the returned count,
  /// or [DTFiltersLocalizations.search] until a count arrives or when it throws.
  ///
  /// A new callback alone doesn't request a new count, so an inline closure
  /// is fine. The latest callback is used for the next request. Change the
  /// screen `key` to force a new count.
  final DTFiltersResultsCountCallback? resultsCount;

  /// Wait after the last filter change before calling [resultsCount], so
  /// fast changes (e.g. dragging the price slider) make one request.
  final Duration resultsCountDebounce;

  /// Categories to display, defaults to every [DTFiltersState.categories].
  ///
  /// One category shows a single screen without tabs, several show tabs and
  /// an empty list shows the empty view. Values are read from the store, so
  /// every category must be in [DTFiltersState.categories] (asserted).
  final List<DTFilterCategory>? categories;

  /// Reload action of the empty view, shown when there are no categories.
  final Future<void> Function()? onReload;

  /// Texts of the screen, defaults to [DTFiltersLocalizations.of] which falls
  /// back to English. Extend [DTFiltersLocalizations] to translate them.
  final DTFiltersLocalizations? localizations;

  @override
  State<DTFiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<DTFiltersScreen> {
  Widget _tabWithClearButton(
    DTFilterCategory category,
    DTFiltersLocalizations localizations,
  ) {
    return Tab(
      child: Row(
        mainAxisSize: .min,
        spacing: 4,
        children: <Widget>[
          Text(category.title(localizations), style: TextStyle(fontSize: 16)),
          IconButton(
            icon: Icon(
              Icons.clear,
              size: 18.0,
              color: Theme.of(context).colorScheme.onSurface,
            ),
            tooltip: localizations.clearAll,
            visualDensity: .compact,
            onPressed: () => category.resetChildren(),
          ),
        ],
      ),
    );
  }

  Widget _addPaddingToComponent(Widget child) {
    return Padding(padding: edgeInsetsScreenPadding, child: child);
  }

  Widget _presentFilterCategory(
    DTFilterCategory category,
    DTFiltersLocalizations localizations,
  ) {
    return SafeArea(
      child: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              children: category
                  .generateChildren()
                  .map<Widget>(
                    (filterType) => switch (filterType.viewType) {
                      .singleChoiceSelectable => switch (filterType) {
                        final DTFilterSingleChoiceType<Enum> dropDownType =>
                          _addPaddingToComponent(
                            DTFiltersWidgets.dropDownField(
                              filterType: dropDownType,
                              category: category,
                            ),
                          ),
                        _ => SizedBox(),
                      },
                      .rangeSlider => switch (filterType) {
                        final DTFilterRangeType sliderType =>
                          DTFiltersWidgets.rangeSliderField(
                            sliderType: sliderType,
                            category: category,
                          ),
                        _ => SizedBox(),
                      },
                      .singleSlider => switch (filterType) {
                        final DTFilterValueType sliderType =>
                          DTFiltersWidgets.singleSliderField(
                            sliderType: sliderType,
                            category: category,
                          ),
                        _ => SizedBox(),
                      },
                      .multipleChoiceSelectable => switch (filterType) {
                        final DTFilterMultipleChoiceSelectableType<Enum>
                        pickerType =>
                          DTFiltersWidgets.checkboxPickerFields(
                            propertyTypes: pickerType,
                            category: category,
                          ),
                        _ => SizedBox(),
                      },
                      .search => switch (filterType) {
                        final DTFilterSearchType searchType =>
                          _addPaddingToComponent(
                            DTFiltersWidgets.searchTextField(
                              searchType: searchType,
                              category: category,
                            ),
                          ),
                        _ => SizedBox(),
                      },
                    },
                  )
                  .toList(),
            ),
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                  offset: Offset(0, 4),
                  blurRadius: 8,
                ),
              ],
            ),
            padding: .only(
              left: screenPadding,
              top: 6,
              right: screenPadding,
              bottom: 6,
            ),
            child: DTFiltersWidgets.searchButton(
              category: category,
              localizations: localizations,
              resultsCount: widget.resultsCount,
              debounce: widget.resultsCountDebounce,
              onPressed: () {
                category.setAsSelected();
                widget.onSearch(context, category);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _presentFiltersWithTabController(
    Set<DTFilterCategory> categories,
    DTFiltersLocalizations localizations,
  ) {
    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        appBar: AppBar(
          bottom: TabBar(
            indicatorColor: Theme.of(context).colorScheme.onSurface,
            isScrollable: true,
            tabs: categories
                .map(
                  (category) => category.areChildrenInDefaultState()
                      ? Tab(
                          child: Text(
                            category.title(localizations),
                            style: TextStyle(fontSize: 16),
                          ),
                        )
                      : _tabWithClearButton(category, localizations),
                )
                .toList(),
          ),
          title: Text(localizations.filters),
        ),
        // _presentFilterCategory applies the SafeArea.
        body: TabBarView(
          children: categories.map((category) {
            return _presentFilterCategory(category, localizations);
          }).toList(),
        ),
      ),
    );
  }

  Widget _presentFiltersWithSingleCategory(
    DTFilterCategory category,
    DTFiltersLocalizations localizations,
  ) {
    bool areChildrenInDefaultState = category.areChildrenInDefaultState();
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.filters),
        actions: <Widget>[
          TextButton(
            child: areChildrenInDefaultState
                ? SizedBox()
                : Text(localizations.clearAll),
            onPressed: areChildrenInDefaultState
                ? null
                : () => category.resetChildren(),
          ),
        ],
      ),
      body: _presentFilterCategory(category, localizations),
    );
  }

  Widget _presentEmptyView(DTFiltersLocalizations localizations) {
    return Scaffold(
      appBar: AppBar(title: Text(localizations.filters)),
      body: DTFiltersWidgets.emptyView(onReload: widget.onReload),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations =
        widget.localizations ?? DTFiltersLocalizations.of(context);
    // Rebuild on every store change so all fields reflect the stored values.
    return ListenableBuilder(
      listenable: DTFilters.changes,
      builder: (context, _) {
        final state = DTFilters.store.state;
        assert(
          widget.categories?.every((c) => state.categoryFor(c) != null) ?? true,
          'Every category passed to DTFiltersScreen.categories must be in '
          'DTFilters.store.state, otherwise its changes are ignored. Missing: '
          '${widget.categories?.where((c) => state.categoryFor(c) == null).map((c) => c.runtimeType).join(', ')}',
        );
        final categories =
            (widget.categories?.map((c) => state.categoryFor(c) ?? c) ??
                    state.categories)
                .toSet();
        return DTFiltersLocalizationsScope(
          localizations: localizations,
          child: switch (categories.length) {
            0 => _presentEmptyView(localizations),
            1 => _presentFiltersWithSingleCategory(
              categories.first,
              localizations,
            ),
            _ => _presentFiltersWithTabController(categories, localizations),
          },
        );
      },
    );
  }
}
