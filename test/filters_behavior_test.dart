import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:dt_filters/dt_filters.dart';

import 'support/test_filters.dart';

void main() {
  late GetIt locator;

  setUp(() {
    locator = GetIt.asNewInstance();
    DTFilters.configure(
      DTDefaultFiltersStore(
        DTFiltersState(categories: [...testCategories, const _AppCategory()]),
      ),
      locator: locator,
    );
  });

  tearDown(() => locator.reset());

  group('DTFilterValues', () {
    test('are equal by content, sets included', () {
      const empty = DTFilterValues();
      final a = empty.set(SizeType.sizeKey, SizeOption.large).set(
        ExtrasType.extrasKey,
        {ExtraOption.wifi, ExtraOption.pool},
      );
      final b = empty
          .set(ExtrasType.extrasKey, {ExtraOption.pool, ExtraOption.wifi})
          .set(SizeType.sizeKey, SizeOption.large);

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(b.set(SizeType.sizeKey, SizeOption.small)));
      expect(a, isNot(b.set(ExtrasType.extrasKey, {ExtraOption.wifi})));
      expect(a, isNot(b.set(SizeType.sizeKey, null)));
      expect(empty, const DTFilterValues());
    });
  });

  group('search button', () {
    testWidgets('works with labels that cast the localizations and requests '
        'a count when values with the same label change', (tester) async {
      final requested = <DTFilterValues>[];
      await tester.pumpWidget(
        MaterialApp(
          home: DTFiltersScreen(
            categories: const [_AppCategory()],
            localizations: const _AppLocalizations(),
            resultsCountDebounce: Duration.zero,
            resultsCount: (category) async {
              requested.add(category.values);
              return requested.length;
            },
            onSearch: (_, _) {},
          ),
        ),
      );
      await tester.pump();

      const _ModeType().updateSelected(const _AppCategory(), .b);
      await tester.pump();
      await tester.pump();
      const _ModeType().updateSelected(const _AppCategory(), .c);
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(requested, hasLength(3));
      expect(find.text('Show 3 results'), findsOneWidget);
    });

    testWidgets('a new inline resultsCount closure does not request again, '
        'but the latest one is used for the next change', (tester) async {
      final calls = <int>[];
      late StateSetter rebuild;
      var generation = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              final current = generation;
              return DTFiltersScreen(
                categories: const [HomesCategory()],
                resultsCountDebounce: Duration.zero,
                resultsCount: (_) async {
                  calls.add(current);
                  return 1;
                },
                onSearch: (_, _) {},
              );
            },
          ),
        ),
      );
      await tester.pump();
      expect(calls, [0]);

      rebuild(() => generation++);
      await tester.pump();
      await tester.pump();
      expect(calls, [0]);

      const SizeType().updateSelected(const HomesCategory(), .large);
      await tester.pump();
      await tester.pump();
      expect(calls, [0, 1]);
    });

    testWidgets('requests a count when resultsCount is added', (tester) async {
      DTFiltersResultsCountCallback? resultsCount;
      late StateSetter rebuild;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return DTFiltersScreen(
                categories: const [HomesCategory()],
                resultsCount: resultsCount,
                onSearch: (_, _) {},
              );
            },
          ),
        ),
      );
      expect(find.text('Search'), findsOneWidget);

      rebuild(() => resultsCount = (_) async => 7);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Show 7 results'), findsOneWidget);
    });
  });

  test('range labels use valueLabel', () {
    const PriceType().updateSelected(
      const HomesCategory(),
      DTFilterRange(min: 10, max: 500),
    );

    expect(const HomesCategory().selectedFilterValues(), [
      'Homes',
      'min: \$ 10',
      'max: \$ 500',
    ]);
  });

  testWidgets('asserts when a passed category is not in the state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(
          categories: const [TripsCategory()],
          onSearch: (_, _) {},
        ),
      ),
    );

    expect(
      tester.takeException(),
      isA<AssertionError>().having(
        (error) => error.message,
        'message',
        contains('TripsCategory'),
      ),
    );
  });

  group('changes', () {
    test('notify only when the state changes', () {
      var notified = 0;
      void listener() => notified++;
      DTFilters.changes.addListener(listener);
      addTearDown(() => DTFilters.changes.removeListener(listener));

      DTFilters.store.dispatch(Object());
      const SizeType().updateSelected(const LandsCategory(), .large);
      expect(notified, 0);

      const SizeType().updateSelected(const HomesCategory(), .large);
      expect(notified, 1);

      DTFilters.notifyChanged();
      expect(notified, 2);
    });

    testWidgets('notifyChanged rebuilds the screen for an external store', (
      tester,
    ) async {
      var external = DTFiltersState(categories: const [SingleCategory()]);
      DTFilters.configure(
        DTCallbackFiltersStore(
          state: () => external,
          dispatch: (action) => external = filtersReducer(external, action),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(home: DTFiltersScreen(onSearch: (_, _) {})),
      );
      expect(find.text('Clear all'), findsNothing);

      // Dispatched straight to the app store, not through DTFilters.store.
      external = filtersReducer(
        external,
        const SizeType().updateAction(const SingleCategory(), .large),
      );
      await tester.pump();
      expect(find.text('Clear all'), findsNothing);

      DTFilters.notifyChanged();
      await tester.pump();
      expect(find.text('Clear all'), findsOneWidget);
    });
  });

  test('selected reads a category that is not in the store from itself', () {
    final detached = const TripsCategory().copyWith(
      values: const DTFilterValues().set(DistanceType.distanceKey, 10.0),
    );

    expect(const DistanceType().selected(detached), 10);
    expect(detached.selectedFilterValues(), ['Trips', '10 km']);
  });

  testWidgets('collapsedOptionsCount sets the options shown before Show More', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(
          categories: const [_AppCategory()],
          localizations: const _AppLocalizations(),
          onSearch: (_, _) {},
        ),
      ),
    );

    expect(find.byType(CheckboxListTile), findsOneWidget);
    await tester.tap(find.text('Show More'));
    await tester.pump();
    expect(find.byType(CheckboxListTile), findsNWidgets(2));
    expect(DTFilterMultipleChoiceSelectableType.showLessCount, 3);
  });

  testWidgets('filter titles follow the theme', (tester) async {
    final theme = ThemeData(brightness: .dark);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: DTFiltersScreen(
          categories: const [HomesCategory()],
          onSearch: (_, _) {},
        ),
      ),
    );

    for (final title in ['Price', 'Extras']) {
      expect(
        tester.widget<Text>(find.text(title)).style?.color,
        theme.colorScheme.onSurfaceVariant,
      );
    }
  });

  testWidgets('the search bar grows with large text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(3)),
          child: DTFiltersScreen(
            categories: const [HomesCategory()],
            onSearch: (_, _) {},
          ),
        ),
      ),
    );

    final button = find.ancestor(
      of: find.text('Search'),
      matching: find.byType(DTFiltersButton),
    );
    expect(
      tester.getSize(button).height,
      greaterThanOrEqualTo(tester.getSize(find.text('Search')).height),
    );
    expect(tester.getSize(button).width, 800 - 2 * 20);
  });

  testWidgets('the clear button of a tab is large enough to tap', (
    tester,
  ) async {
    const SizeType().updateSelected(const HomesCategory(), .large);
    await tester.pumpWidget(
      MaterialApp(
        home: DTFiltersScreen(
          categories: const [HomesCategory(), RoomsCategory()],
          onSearch: (_, _) {},
        ),
      ),
    );

    final clear = find.widgetWithIcon(IconButton, Icons.clear);
    final size = tester.getSize(clear);
    expect(size.width, greaterThanOrEqualTo(40));
    expect(size.height, greaterThanOrEqualTo(40));

    await tester.tap(clear);
    await tester.pump();
    expect(const HomesCategory().areChildrenInDefaultState(), isTrue);
    expect(find.byIcon(Icons.clear), findsNothing);
  });

  testWidgets('empty view without onReload is not a disabled button', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DTFiltersEmptyView()));
    expect(find.byType(TextButton), findsNothing);
    expect(find.text('No results found'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(home: DTFiltersEmptyView(onReload: () async {})),
    );
    expect(find.byType(TextButton), findsOneWidget);
  });
}

class _AppLocalizations extends DTFiltersLocalizations {
  const _AppLocalizations();

  String get app => 'App';
  String get mode => 'Mode';
  String get custom => 'Custom';
}

enum _Mode { a, b, c }

/// Casts the localizations like an app that keeps its texts in a subclass,
/// and shows the same label for [_Mode.b] and [_Mode.c].
class _ModeType extends DTFilterSingleChoiceType<_Mode> {
  const _ModeType();

  static const modeKey = DTFilterKey<_Mode>('mode');

  @override
  DTFilterKey<_Mode> get key => modeKey;

  @override
  String title(DTFiltersLocalizations localizations) =>
      (localizations as _AppLocalizations).mode;

  @override
  _Mode get defaultValue => .a;

  @override
  List<_Mode> get options => _Mode.values;

  @override
  String optionLabel(_Mode option, DTFiltersLocalizations localizations) =>
      switch (option) {
        .a => 'Any',
        .b || .c => (localizations as _AppLocalizations).custom,
      };
}

class _FewRulesType extends RulesType {
  const _FewRulesType();

  @override
  int get collapsedOptionsCount => 1;
}

class _AppCategory extends DTFilterCategory {
  const _AppCategory({super.isSelected, super.values});

  @override
  String title(DTFiltersLocalizations localizations) =>
      (localizations as _AppLocalizations).app;

  @override
  _AppCategory copyWith({bool? isSelected, DTFilterValues? values}) =>
      _AppCategory(
        isSelected: isSelected ?? this.isSelected,
        values: values ?? this.values,
      );

  @override
  List<DTFilterType> generateChildren() => const [_ModeType(), _FewRulesType()];
}
