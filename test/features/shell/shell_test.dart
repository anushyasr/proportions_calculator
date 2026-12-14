import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/theme/app_colors.dart';
import 'package:proportions_calculator/core/widgets/calculator_layout.dart';
import 'package:proportions_calculator/features/emi/presentation/loan_screen.dart';
import 'package:proportions_calculator/features/shell/list_detail.dart';
import 'package:proportions_calculator/features/shell/tool_item.dart';
import 'package:proportions_calculator/features/stock_change/presentation/price_change_screen.dart';

import '../../helpers/pump_app.dart';

const phone = Size(360, 800);
const tabletPortrait = Size(700, 1000);
const tabletLandscape = Size(1280, 800);

Finder inAppBar(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

void main() {
  group('router', () {
    testWidgets('/tool/loan-emi opens the EMI tool', (t) async {
      await pumpShell(t, location: '/tool/loan-emi');
      expect(find.byType(LoanScreen), findsOneWidget);
      expect(inAppBar('Loan instalment (EMI)'), findsOneWidget);
    });

    testWidgets('an unknown tool id redirects home', (t) async {
      await pumpShell(t, location: '/tool/nope');
      expect(find.text('What do you want to work out?'), findsOneWidget);
      expect(find.byType(LoanScreen), findsNothing);
      expect(find.byType(PriceChangeScreen), findsNothing);
    });

    testWidgets('an unknown path goes home', (t) async {
      await pumpShell(t, location: '/nowhere/at/all');
      expect(find.text('Search calculators'), findsOneWidget);
    });

    testWidgets('back from a tool goes home', (t) async {
      await pumpShell(t, location: '/tool/loan-emi');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(LoanScreen), findsNothing);
      expect(find.text('Search calculators'), findsOneWidget);
    });

    testWidgets('tapping a tile opens the tool; back returns', (t) async {
      await pumpShell(t, size: const Size(360, 2400));
      await t.tap(find.text('Split an amount'));
      await t.pumpAndSettle();
      expect(inAppBar('Split an amount'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Search calculators'), findsOneWidget);
    });

    testWidgets('a tool page has one settings button, in the app bar', (
      t,
    ) async {
      await pumpShell(t, location: '/tool/split');
      expect(find.byTooltip('Settings'), findsOneWidget);
    });

    testWidgets('expanded width: only the list pane has a settings button', (
      t,
    ) async {
      await pumpShell(t, size: tabletLandscape, location: '/tool/split');
      expect(find.byTooltip('Settings'), findsOneWidget);
      final button = t.getRect(find.byTooltip('Settings'));
      // It sits in the 360 dp list pane, not in the tool's app bar.
      expect(button.right, lessThanOrEqualTo(360));
    });

    testWidgets('settings opens from a tool and returns to it', (t) async {
      await pumpShell(t, location: '/tool/split');
      await t.tap(find.byTooltip('Settings'));
      await t.pumpAndSettle();
      expect(find.text('Appearance'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(inAppBar('Split an amount'), findsOneWidget);
    });

    testWidgets('the gallery route exists in debug builds', (t) async {
      await pumpShell(t, location: '/settings/gallery');
      expect(find.text('Component gallery'), findsOneWidget);
    });
  });

  group('responsive layout', () {
    testWidgets('compact: home is one column of cards, no list pane', (
      t,
    ) async {
      await pumpShell(t, size: const Size(360, 2800));
      expect(find.byType(ListDetail), findsNothing);
      final a = t.getTopLeft(find.text('Price change'));
      final b = t.getTopLeft(find.text('Loan instalment (EMI)'));
      expect(a.dx, b.dx);
      expect(find.byType(BottomNavigationBar), findsNothing);
    });

    testWidgets('medium: home is a two-column grid', (t) async {
      await pumpShell(t, size: Size(tabletPortrait.width, 2000));
      expect(find.byType(ListDetail), findsNothing);
      // Two "Everyday" cards sit side by side.
      final a = t.getTopLeft(find.text('Split an amount'));
      final b = t.getTopLeft(find.text('Rule of three'));
      expect(a.dy, b.dy);
      expect(b.dx, greaterThan(a.dx));
    });

    testWidgets('expanded: / forwards to the first tool in list-detail', (
      t,
    ) async {
      await pumpShell(t, size: tabletLandscape);
      expect(find.byType(ListDetail), findsOneWidget);
      expect(find.byType(PriceChangeScreen), findsOneWidget);
      expect(inAppBar('Price change'), findsOneWidget);
      // No back button in the right pane.
      expect(find.byType(BackButton), findsNothing);
      expect(t.getSize(find.byType(ListDetail).first).width, 1280);
    });

    testWidgets('expanded: / selects the first favourite', (t) async {
      await pumpShell(
        t,
        size: tabletLandscape,
        favourites: ['loan-emi', 'split'],
      );
      expect(find.byType(LoanScreen), findsOneWidget);
    });

    testWidgets('expanded: tapping a tool shows it in the right pane', (
      t,
    ) async {
      await pumpShell(t, size: tabletLandscape);
      await t.tap(find.text('Loan instalment (EMI)'));
      await t.pumpAndSettle();
      expect(find.byType(LoanScreen), findsOneWidget);
      expect(find.byType(PriceChangeScreen), findsNothing);
      expect(inAppBar('Loan instalment (EMI)'), findsOneWidget);
      // Still one list-detail, not a second page on top.
      expect(find.byType(ListDetail), findsOneWidget);
    });

    testWidgets('expanded: back exits the app instead of going home', (
      t,
    ) async {
      var exited = false;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.pop') exited = true;
          return null;
        },
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpShell(t, size: tabletLandscape, location: '/tool/split');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(exited, isTrue);
    });
  });

  group('state across breakpoints', () {
    Future<void> resize(WidgetTester t, Size size) async {
      t.view.physicalSize = size;
      await t.pumpAndSettle();
    }

    testWidgets('expanded -> compact keeps what was typed (and back)', (
      t,
    ) async {
      await pumpShell(t, size: tabletLandscape, location: '/tool/price-change');
      await t.enterText(find.byType(TextField).at(1), '100');
      await t.pump();
      expect(find.widgetWithText(TextField, '100'), findsOneWidget);

      await resize(t, phone);
      expect(find.byType(ListDetail), findsNothing);
      expect(inAppBar('Price change'), findsOneWidget);
      expect(find.widgetWithText(TextField, '100'), findsOneWidget);

      await resize(t, tabletLandscape);
      expect(find.byType(ListDetail), findsOneWidget);
      expect(find.widgetWithText(TextField, '100'), findsOneWidget);
    });

    testWidgets('compact -> expanded keeps what was typed', (t) async {
      await pumpShell(t, size: phone, location: '/tool/price-change');
      await t.enterText(find.byType(TextField).first, '250');
      await t.pump();
      await resize(t, tabletLandscape);
      expect(find.byType(ListDetail), findsOneWidget);
      expect(find.widgetWithText(TextField, '250'), findsOneWidget);
    });

    testWidgets('medium <-> compact (rotation) keeps what was typed', (
      t,
    ) async {
      await pumpShell(t, size: tabletPortrait, location: '/tool/price-change');
      await t.enterText(find.byType(TextField).first, '77');
      await resize(t, const Size(800, 480));
      expect(find.widgetWithText(TextField, '77'), findsOneWidget);
      await resize(t, phone);
      expect(find.widgetWithText(TextField, '77'), findsOneWidget);
    });

    testWidgets('expanded -> compact: back goes home', (t) async {
      await pumpShell(t, size: tabletLandscape, location: '/tool/split');
      await resize(t, phone);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Search calculators'), findsOneWidget);
    });
  });

  group('home', () {
    testWidgets('search filters by title, description and keyword', (t) async {
      await pumpShell(t, size: const Size(360, 2400));
      await t.enterText(find.byType(TextField), 'emi');
      await t.pump();
      expect(find.text('Loan instalment (EMI)'), findsOneWidget);
      expect(find.text('Price change'), findsNothing);
      // The "Loans" chip and its section header.
      expect(find.text('Loans'), findsNWidgets(2));
      // "Everyday" is only a chip: its section is hidden.
      expect(find.text('Everyday'), findsOneWidget);

      await t.enterText(find.byType(TextField), 'divide');
      await t.pump();
      expect(find.text('Split an amount'), findsOneWidget);
      expect(find.text('Loan instalment (EMI)'), findsNothing);

      await t.enterText(find.byType(TextField), 'gain');
      await t.pump();
      expect(find.text('Price change'), findsOneWidget);
    });

    testWidgets('the Trading chip lists 4 tools in registry order', (t) async {
      await pumpShell(t, size: const Size(412, 2000));
      await t.tap(find.widgetWithText(ChoiceChip, 'Trading'));
      await t.pump();
      expect(find.byType(ToolTile), findsNWidgets(4));
      final ids = [
        for (final tile in t.widgetList<ToolTile>(find.byType(ToolTile)))
          tile.tool.id,
      ];
      expect(ids, [
        'price-change',
        'average-price',
        'profit-loss',
        'position-size',
      ]);
    });

    testWidgets('search finds the new tools by their keywords', (t) async {
      await pumpShell(t, size: const Size(412, 2000));
      await t.enterText(find.byType(TextField), 'stop loss');
      await t.pump();
      expect(find.byType(ToolTile), findsOneWidget);
      expect(find.text('Position size'), findsOneWidget);

      await t.enterText(find.byType(TextField), 'break even');
      await t.pump();
      expect(find.byType(ToolTile), findsOneWidget);
      expect(find.text('Profit & loss'), findsOneWidget);

      await t.enterText(find.byType(TextField), 'cost basis');
      await t.pump();
      expect(find.text('Average price'), findsOneWidget);
    });

    testWidgets('no match shows the empty state', (t) async {
      await pumpShell(t);
      await t.enterText(find.byType(TextField), 'zzzz');
      await t.pump();
      expect(find.text('No calculators match "zzzz"'), findsOneWidget);
      expect(find.text('Price change'), findsNothing);
    });

    testWidgets('clearing the search brings every tool back', (t) async {
      await pumpShell(t);
      await t.enterText(find.byType(TextField), 'zzzz');
      await t.pump();
      await t.tap(find.byTooltip('Clear'));
      await t.pump();
      expect(find.text('Price change'), findsOneWidget);
    });

    testWidgets('favourites: star in the tool, shown on home, persisted', (
      t,
    ) async {
      await pumpShell(t, size: const Size(360, 2400));
      expect(find.text('Pinned'), findsNothing);

      await t.tap(find.text('Rule of three'));
      await t.pumpAndSettle();
      expect(find.byTooltip('Add to favourites'), findsOneWidget);
      await t.tap(find.byTooltip('Add to favourites'));
      await t.pump();
      expect(find.byTooltip('Remove from favourites'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();

      expect(find.text('Pinned'), findsOneWidget);
      // Once in the pinned section, once in its category.
      expect(find.text('Rule of three'), findsNWidgets(2));

      await t.tap(find.text('Rule of three').first);
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Remove from favourites'));
      await t.pump();
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Pinned'), findsNothing);
    });

    testWidgets('long press opens the favourites menu', (t) async {
      await pumpShell(t, size: const Size(360, 2800));
      await t.longPress(find.text('Split an amount'));
      await t.pumpAndSettle();
      await t.tap(find.text('Add to favourites'));
      await t.pumpAndSettle();
      expect(find.text('Pinned'), findsOneWidget);

      await t.longPress(find.text('Split an amount').last);
      await t.pumpAndSettle();
      expect(find.text('Remove from favourites'), findsOneWidget);
      await t.tap(find.text('Remove from favourites'));
      await t.pumpAndSettle();
      expect(find.text('Pinned'), findsNothing);
    });
  });

  group('home: chips, grid and pinned', () {
    const tall = Size(412, 2800);
    final tiles = [
      for (final id in [
        'price-change',
        'average-price',
        'profit-loss',
        'position-size',
        'cagr',
        'compound-interest',
        'recurring-investment',
        'split',
        'rule-of-three',
        'loan-emi',
        'percentage',
      ])
        find.byKey(ValueKey('tile-$id')),
    ];

    testWidgets('a chip filters the tools and hides the section headers', (
      t,
    ) async {
      await pumpShell(t, size: tall);
      expect(find.byType(ToolTile), findsNWidgets(11));
      // "All": a header per category as well as the chip.
      expect(find.text('Loans'), findsNWidgets(2));

      await t.ensureVisible(find.widgetWithText(ChoiceChip, 'Loans'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ChoiceChip, 'Loans'));
      await t.pump();
      expect(find.byType(ToolTile), findsOneWidget);
      expect(find.text('Loan instalment (EMI)'), findsOneWidget);
      expect(find.text('Loans'), findsOneWidget); // the chip only

      await t.ensureVisible(find.widgetWithText(ChoiceChip, 'All'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ChoiceChip, 'All'));
      await t.pump();
      expect(find.byType(ToolTile), findsNWidgets(11));
    });

    testWidgets('chips are All, then one per used category', (t) async {
      await pumpShell(t, size: tall);
      final labels = [
        for (final c in t.widgetList<ChoiceChip>(find.byType(ChoiceChip)))
          (c.label as Text).data,
      ];
      expect(labels, ['All', 'Trading', 'Investing', 'Loans', 'Everyday']);
    });

    testWidgets('searching ignores the chip, and the chips stay', (t) async {
      await pumpShell(t, size: tall);
      await t.ensureVisible(find.widgetWithText(ChoiceChip, 'Loans'));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ChoiceChip, 'Loans'));
      await t.pump();
      expect(find.byType(ToolTile), findsOneWidget);

      await t.enterText(find.byType(TextField), 'split');
      await t.pump();
      expect(find.text('Split an amount'), findsOneWidget);
      expect(find.text('Loan instalment (EMI)'), findsNothing);
      expect(find.byType(ChoiceChip), findsNWidgets(5));

      // Clearing the search returns to the selected chip.
      await t.tap(find.byTooltip('Clear'));
      await t.pump();
      expect(find.byType(ToolTile), findsOneWidget);
      expect(find.text('Loan instalment (EMI)'), findsOneWidget);
    });

    // Three pinned tools fill the first grid: their rows show the columns.
    const pinned = ['price-change', 'split', 'rule-of-three'];

    testWidgets('2 columns at 412 dp', (t) async {
      await pumpShell(t, size: tall, favourites: pinned);
      final first = find.byType(ToolTile).at(0);
      final second = find.byType(ToolTile).at(1);
      final third = find.byType(ToolTile).at(2);
      expect(t.getTopLeft(first).dy, t.getTopLeft(second).dy);
      expect(t.getTopLeft(third).dy, greaterThan(t.getTopLeft(first).dy));
      expect(t.getTopLeft(third).dx, t.getTopLeft(first).dx);
    });

    testWidgets('3 columns at 700 dp', (t) async {
      await pumpShell(t, size: const Size(700, 1000), favourites: pinned);
      final dys = {
        for (var i = 0; i < 3; i++)
          t.getTopLeft(find.byType(ToolTile).at(i)).dy,
      };
      expect(dys, hasLength(1));
    });

    testWidgets('tiles are at least 150 dp tall and tinted by category', (
      t,
    ) async {
      await pumpShell(t, size: tall);
      for (final f in tiles) {
        expect(t.getSize(f).height, greaterThanOrEqualTo(150));
      }
      final loan = find.byKey(const ValueKey('tile-loan-emi'));
      final colors = Theme.of(t.element(loan)).extension<AppColors>()!;
      final material = t.widget<Material>(
        find.descendant(of: loan, matching: find.byType(Material)).first,
      );
      expect(material.color, colors.loansTint.tile);
    });

    testWidgets('pinned tools come first', (t) async {
      await pumpShell(t, size: tall, favourites: ['loan-emi']);
      expect(find.text('Pinned'), findsOneWidget);
      final pinned = t.getTopLeft(find.text('Pinned'));
      final pinnedTile = t.getTopLeft(find.byType(ToolTile).first);
      final firstCategory = t.getTopLeft(find.text('Trading').last);
      expect(pinned.dy, lessThan(pinnedTile.dy));
      expect(pinnedTile.dy, lessThan(firstCategory.dy));
      // The pinned tile is the loan tool.
      expect(
        find.descendant(
          of: find.byType(ToolTile).first,
          matching: find.text('Loan instalment (EMI)'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the header shows the app name once collapsed', (t) async {
      await pumpShell(t, size: const Size(360, 600));
      expect(find.text('What do you want to work out?'), findsOneWidget);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await t.pumpAndSettle();
      expect(find.text('Stock & Finance Calculator'), findsOneWidget);
    });

    testWidgets('tiles grow at 2.0× text and never clip', (t) async {
      await pumpShell(t, textScale: 2);
      expect(t.takeException(), isNull);
      final tile = find.byType(ToolTile).first;
      expect(t.getSize(tile).height, greaterThan(150));
    });
  });

  group('large text', () {
    testWidgets('home at 2.0x on 360x800 has no overflow', (t) async {
      await pumpShell(t, textScale: 2, favourites: ['loan-emi', 'split']);
      expect(t.takeException(), isNull);
      await t.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });

    for (final id in [
      'price-change',
      'average-price',
      'profit-loss',
      'position-size',
      'split',
      'rule-of-three',
      'loan-emi',
      'cagr',
      'compound-interest',
      'recurring-investment',
      'percentage',
    ]) {
      testWidgets('tool page $id at 2.0x on 360x800 has no overflow', (
        t,
      ) async {
        await pumpShell(t, textScale: 2, location: '/tool/$id');
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('list pane at 2.0x on 1280x800 has no overflow', (t) async {
      await pumpShell(t, size: tabletLandscape, textScale: 2);
      expect(t.takeException(), isNull);
    });
  });

  group('CalculatorLayout', () {
    Future<void> pumpLayout(WidgetTester t, double width) async {
      setScreen(t, Size(width, 800));
      await t.pumpWidget(
        testApp(
          const Scaffold(
            body: CalculatorLayout(
              mode: Text('mode'),
              inputs: SizedBox(height: 2000, child: Text('inputs')),
              results: Text('results'),
            ),
          ),
        ),
      );
    }

    testWidgets('one column below 720: mode, inputs, results', (t) async {
      await pumpLayout(t, 600);
      final m = t.getTopLeft(find.text('mode'));
      final i = t.getTopLeft(find.text('inputs'));
      final r = t.getTopLeft(find.text('results'));
      expect(m.dx, i.dx);
      expect(m.dy, lessThan(i.dy));
      expect(i.dy, lessThan(r.dy));
    });

    testWidgets('two columns from 720: results stay while inputs scroll', (
      t,
    ) async {
      await pumpLayout(t, 900);
      final before = t.getTopLeft(find.text('results'));
      final inputsBox = t.getSize(find.byType(SingleChildScrollView).first);
      expect(inputsBox.width, CalculatorLayout.maxInputsWidth);
      expect(before.dx, greaterThan(CalculatorLayout.maxInputsWidth));

      await t.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -500),
      );
      await t.pump();
      expect(t.getTopLeft(find.text('results')), before);
    });
  });
}
