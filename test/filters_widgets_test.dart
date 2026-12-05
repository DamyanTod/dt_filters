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
      DTDefaultFiltersStore(DTFiltersState(categories: testCategories)),
      locator: locator,
    );
  });

  tearDown(() => locator.reset());

  Future<void> pumpScreen(
    WidgetTester tester, {
    List<DTFilterCategory>? categories,
  }) => tester.pumpWidget(
    MaterialApp(
      home: DTFiltersScreen(categories: categories, onSearch: (_, _) {}),
    ),
  );

  testWidgets('default widgets are shown when nothing is registered', (
    tester,
  ) async {
    await pumpScreen(tester, categories: const [RoomsCategory()]);

    expect(find.byType(DTFiltersButton), findsWidgets);
    expect(find.byType(_BrandFiltersButton), findsNothing);
  });

  testWidgets('a registered DTFiltersButton subclass replaces every button', (
    tester,
  ) async {
    locator.registerSingleton<DTFiltersButtonFactory>(_BrandFiltersButton.new);
    await pumpScreen(tester, categories: const [RoomsCategory()]);

    expect(find.byType(_BrandFiltersButton), findsWidgets);
    expect(find.text('Brand: Search'), findsOneWidget);
    expect(find.byType(DTFiltersButton), findsNothing);
  });

  testWidgets('a registered stateful subclass replaces the empty view', (
    tester,
  ) async {
    locator.registerSingleton<DTFiltersEmptyViewFactory>(_BrandEmptyView.new);
    await pumpScreen(tester, categories: const []);

    expect(find.text('Brand empty'), findsOneWidget);
    expect(find.text('No results found'), findsNothing);
  });
}

class _BrandFiltersButton extends DTFiltersButton {
  const _BrandFiltersButton({
    super.key,
    required super.textLabel,
    required super.onPressed,
    super.type,
    super.isLoading,
  });

  @override
  Widget build(BuildContext context) =>
      FilledButton(onPressed: onPressed, child: Text('Brand: $textLabel'));
}

class _BrandEmptyView extends DTFiltersEmptyView {
  const _BrandEmptyView({super.key, super.onReload});

  @override
  State<DTFiltersEmptyView> createState() => _BrandEmptyViewState();
}

class _BrandEmptyViewState extends DTFiltersEmptyViewState {
  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: reload, child: const Text('Brand empty'));
}
