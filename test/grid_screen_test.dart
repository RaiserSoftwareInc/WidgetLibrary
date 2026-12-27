import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widget_library/src/screens/detail_screen.dart';
import 'package:widget_library/widget_library.dart';

CatalogEntry _entry(String name, {String? category}) => CatalogEntry(
      name: name,
      category: category,
      states: {'default': (_) => Text('preview:$name')},
    );

CatalogEntry _button({ButtonStyle? style}) => CatalogEntry(
      name: 'Button',
      states: {
        'default': (_) => FilledButton(
              style: style,
              onPressed: () {},
              child: const Text('Tap me'),
            ),
      },
    );

Color? _paintedColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style?.color;

void main() {
  testWidgets('shows empty state with sample code when entries list is empty',
      (tester) async {
    await tester.pumpWidget(CatalogApp(entriesBuilder: () => const []));
    expect(find.text('No widgets registered'), findsOneWidget);
    expect(find.textContaining('CatalogApp'), findsWidgets);
  });

  testWidgets('renders one tile per entry with name and state count badge',
      (tester) async {
    await tester.pumpWidget(CatalogApp(
      entriesBuilder: () => [
        _entry('Button'),
        CatalogEntry(
          name: 'Card',
          states: {
            'default': (_) => const Text('a'),
            'elevated': (_) => const Text('b'),
          },
        ),
      ],
    ),);
    expect(find.text('Button'), findsOneWidget);
    expect(find.text('Card'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('persistent search bar filters tiles by substring',
      (tester) async {
    await tester.pumpWidget(
      CatalogApp(entriesBuilder: () => [_entry('Button'), _entry('Card')]),
    );

    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    await tester.enterText(field, 'but');
    await tester.pump();

    expect(find.text('Button'), findsOneWidget);
    expect(find.text('Card'), findsNothing);
  });

  testWidgets('shows no-match message when search has no results',
      (tester) async {
    await tester.pumpWidget(
      CatalogApp(entriesBuilder: () => [_entry('Button')]),
    );
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.textContaining('No matches'), findsOneWidget);
  });

  testWidgets(
      'category chip strip appears only when entries provide categories',
      (tester) async {
    await tester.pumpWidget(
      CatalogApp(entriesBuilder: () => [_entry('Button')]),
    );
    expect(find.byType(FilterChip), findsNothing);

    await tester.pumpWidget(
      CatalogApp(
        entriesBuilder: () => [
          _entry('Button', category: 'Inputs'),
          _entry('Card', category: 'Surfaces'),
        ],
      ),
    );
    expect(find.byType(FilterChip), findsWidgets);
    expect(find.widgetWithText(FilterChip, 'All'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Inputs'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Surfaces'), findsOneWidget);
  });

  testWidgets('selecting a category filters the grid', (tester) async {
    await tester.pumpWidget(
      CatalogApp(
        entriesBuilder: () => [
          _entry('Button', category: 'Inputs'),
          _entry('Card', category: 'Surfaces'),
        ],
      ),
    );
    await tester.tap(find.widgetWithText(FilterChip, 'Inputs'));
    await tester.pumpAndSettle();
    expect(find.text('Button'), findsOneWidget);
    expect(find.text('Card'), findsNothing);
  });

  testWidgets('tapping tile pushes DetailScreen', (tester) async {
    await tester.pumpWidget(CatalogApp(entriesBuilder: () => [_entry('Button')]));
    await tester.tap(find.text('Button'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailScreen), findsOneWidget);
  });

  testWidgets('theme toggle flips MaterialApp.themeMode', (tester) async {
    await tester.pumpWidget(CatalogApp(entriesBuilder: () => [_entry('Button')]));
    final before =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;
    expect(before, ThemeMode.light);

    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pump();

    final after = tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;
    expect(after, ThemeMode.dark);
  });

  testWidgets('search via wl.search_field updates tiles and result count',
      (tester) async {
    await tester.pumpWidget(CatalogApp(
      entriesBuilder: () => [
        _entry('Button'),
        _entry('IconButton'),
        _entry('Card'),
      ],
    ),);
    final count = find.byKey(const ValueKey('wl.grid.result_count'));
    expect(tester.widget<Text>(count).data, '3 results');

    await tester.enterText(
      find.byKey(const ValueKey('wl.search_field')),
      '  BUTTON ',
    );
    await tester.pump();

    expect(tester.widget<Text>(count).data, '2 results');
    expect(find.byKey(const ValueKey('wl.grid_tile.Button')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('wl.grid_tile.IconButton')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('wl.grid_tile.Card')), findsNothing);
  });

  testWidgets('theme toggle keeps the filtered results', (tester) async {
    await tester.pumpWidget(CatalogApp(
      entriesBuilder: () => [
        _entry('Button', category: 'Inputs'),
        _entry('Checkbox', category: 'Inputs'),
        _entry('Card', category: 'Surfaces'),
      ],
    ),);
    await tester.tap(find.byKey(const ValueKey('wl.category_chip.Inputs')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('wl.search_field')),
      'but',
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('wl.grid_tile.Button')), findsOneWidget);
    expect(find.byKey(const ValueKey('wl.grid_tile.Checkbox')), findsNothing);
    expect(find.byKey(const ValueKey('wl.grid_tile.Card')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('wl.app_bar.theme_toggle')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(find.byKey(const ValueKey('wl.grid_tile.Button')), findsOneWidget);
    expect(find.byKey(const ValueKey('wl.grid_tile.Checkbox')), findsNothing);
    expect(find.byKey(const ValueKey('wl.grid_tile.Card')), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('wl.grid.result_count')))
          .data,
      '1 result',
    );
  });

  testWidgets('theme toggle repaints a button label in a tile', (tester) async {
    await tester.pumpWidget(CatalogApp(entriesBuilder: () => [_button()]));
    final light = ThemeData.light(useMaterial3: true).colorScheme;
    final dark = ThemeData.dark(useMaterial3: true).colorScheme;
    expect(_paintedColor(tester, 'Tap me'), light.onPrimary);

    await tester.tap(find.byKey(const ValueKey('wl.app_bar.theme_toggle')));
    await tester.pumpAndSettle();

    expect(_paintedColor(tester, 'Tap me'), dark.onPrimary);
  });

  testWidgets('hot reload repaints an edited button label in a tile',
      (tester) async {
    const before = Color(0xFF112233);
    const after = Color(0xFF445566);
    var color = before;
    await tester.pumpWidget(
      CatalogApp(
        entriesBuilder: () => [
          _button(style: FilledButton.styleFrom(foregroundColor: color)),
        ],
      ),
    );
    expect(_paintedColor(tester, 'Tap me'), before);

    color = after;
    tester.binding.buildOwner!.reassemble(tester.binding.rootElement!);
    await tester.pumpAndSettle();

    expect(_paintedColor(tester, 'Tap me'), after);
  });

  testWidgets('theme toggle builds a tile preview once', (tester) async {
    var builds = 0;
    await tester.pumpWidget(
      CatalogApp(
        entriesBuilder: () => [
          CatalogEntry(
            name: 'Counter',
            states: {
              'default': (_) {
                builds++;
                return const Text('preview');
              },
            },
          ),
        ],
      ),
    );
    builds = 0;

    await tester.tap(find.byKey(const ValueKey('wl.app_bar.theme_toggle')));
    await tester.pumpAndSettle(const Duration(milliseconds: 16));

    expect(builds, 1);
  });

  testWidgets('a repeating animation stays frozen in a tile', (tester) async {
    await tester.pumpWidget(
      CatalogApp(
        entriesBuilder: () => [
          CatalogEntry(
            name: 'Spinner',
            states: {'default': (_) => const CircularProgressIndicator()},
          ),
        ],
      ),
    );
    await tester.tap(find.byKey(const ValueKey('wl.app_bar.theme_toggle')));
    // Times out if the spinner in the tile keeps requesting frames.
    await tester.pumpAndSettle();

    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
