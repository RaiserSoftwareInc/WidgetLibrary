import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_library/widget_library.dart';

CatalogEntry _entry(String name, {String? category}) => CatalogEntry(
      name: name,
      category: category,
      states: {'default': (_) => Text('preview:$name')},
    );

void main() {
  testWidgets('grid surfaces expose stable Marionette keys', (tester) async {
    await tester.pumpWidget(CatalogApp(
      entriesBuilder: () => [
        _entry('Button', category: 'Inputs'),
        _entry('Card', category: 'Surfaces'),
      ],
    ),);

    expect(find.byKey(const ValueKey('wl.search_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('wl.app_bar.theme_toggle')),
        findsOneWidget,);
    expect(find.byKey(const ValueKey('wl.category_chip.All')), findsOneWidget);
    expect(find.byKey(const ValueKey('wl.category_chip.Inputs')),
        findsOneWidget,);
    expect(find.byKey(const ValueKey('wl.grid_tile.Button')), findsOneWidget);
    expect(find.byKey(const ValueKey('wl.grid_tile.Card')), findsOneWidget);
  });

  testWidgets('detail surfaces expose stable Marionette keys', (tester) async {
    final entry = CatalogEntry(name: 'Button', states: {
      'default': (_) => const Text('STATE-default'),
      'disabled': (_) => const Text('STATE-disabled'),
    },);
    await tester.pumpWidget(CatalogApp(entriesBuilder: () => [entry]));
    await tester.tap(find.text('Button'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('wl.app_bar.specs')), findsOneWidget);
    expect(find.byKey(const ValueKey('wl.app_bar.theme_toggle')),
        findsOneWidget,);
    expect(find.byKey(const ValueKey('wl.detail.variant.default')),
        findsOneWidget,);
    expect(find.byKey(const ValueKey('wl.detail.variant.disabled')),
        findsOneWidget,);
  });

  testWidgets('empty state exposes copy key', (tester) async {
    await tester.pumpWidget(CatalogApp(entriesBuilder: () => const []));
    expect(find.byKey(const ValueKey('wl.empty_state.copy')), findsOneWidget);
  });

  testWidgets('grid exposes screen root + result count keys', (tester) async {
    await tester.pumpWidget(CatalogApp(
      entriesBuilder: () => [
        _entry('Button', category: 'Inputs'),
        _entry('Card', category: 'Surfaces'),
      ],
    ),);

    expect(find.byKey(const ValueKey('wl.grid_screen')), findsOneWidget);
    final count = find.byKey(const ValueKey('wl.grid.result_count'));
    expect(count, findsOneWidget);
    expect(tester.widget<Text>(count).data, '2 results');
  });

  testWidgets('grid result count uses singular for one match', (tester) async {
    await tester.pumpWidget(CatalogApp(
      entriesBuilder: () => [_entry('Button', category: 'Inputs')],
    ),);

    expect(find.byKey(const ValueKey('wl.grid.result_count')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('wl.grid.result_count'))).data,
      '1 result',
    );
  });

  testWidgets('detail exposes screen root key', (tester) async {
    final entry = CatalogEntry(name: 'Button', states: {
      'default': (_) => const Text('STATE-default'),
    },);
    await tester.pumpWidget(CatalogApp(entriesBuilder: () => [entry]));
    await tester.tap(find.text('Button'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('wl.detail_screen')), findsOneWidget);
  });

  testWidgets('grid exposes no_matches key on dead-end search', (tester) async {
    await tester.pumpWidget(CatalogApp(
      entriesBuilder: () => [_entry('Button', category: 'Inputs')],
    ),);

    await tester.enterText(
      find.byKey(const ValueKey('wl.search_field')),
      'zzzznope',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('wl.grid.no_matches')), findsOneWidget);
    expect(find.byKey(const ValueKey('wl.grid.result_count')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('wl.grid.result_count'))).data,
      '0 results',
    );
  });
}
