import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proportions_calculator/core/widgets/calculator_layout.dart';
import 'package:proportions_calculator/features/emi/presentation/loan_screen.dart';
import 'package:proportions_calculator/features/shell/list_detail.dart';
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
      expect(find.text('Calculators'), findsWidgets);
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

    testWidgets('tapping a card opens the tool; back returns', (t) async {
      await pumpShell(t);
      await t.tap(find.text('Split an amount'));
      await t.pumpAndSettle();
      expect(inAppBar('Split an amount'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Search calculators'), findsOneWidget);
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
      await pumpShell(t, size: phone);
      expect(find.byType(ListDetail), findsNothing);
      final a = t.getTopLeft(find.text('Price change'));
      final b = t.getTopLeft(find.text('Loan instalment (EMI)'));
      expect(a.dx, b.dx);
      expect(find.byType(BottomNavigationBar), findsNothing);
    });

    testWidgets('medium: home is a two-column grid', (t) async {
      await pumpShell(t, size: tabletPortrait);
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
      await pumpShell(t);
      await t.enterText(find.byType(TextField), 'emi');
      await t.pump();
      expect(find.text('Loan instalment (EMI)'), findsOneWidget);
      expect(find.text('Price change'), findsNothing);
      expect(find.text('Loans'), findsOneWidget);
      expect(find.text('Everyday'), findsNothing);

      await t.enterText(find.byType(TextField), 'divide');
      await t.pump();
      expect(find.text('Split an amount'), findsOneWidget);
      expect(find.text('Loan instalment (EMI)'), findsNothing);

      await t.enterText(find.byType(TextField), 'gain');
      await t.pump();
      expect(find.text('Price change'), findsOneWidget);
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
      await pumpShell(t);
      expect(find.text('Favourites'), findsNothing);

      await t.tap(find.text('Rule of three'));
      await t.pumpAndSettle();
      expect(find.byTooltip('Add to favourites'), findsOneWidget);
      await t.tap(find.byTooltip('Add to favourites'));
      await t.pump();
      expect(find.byTooltip('Remove from favourites'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();

      expect(find.text('Favourites'), findsOneWidget);
      // Once in the favourites row, once in its category.
      expect(find.text('Rule of three'), findsNWidgets(2));

      await t.tap(find.text('Rule of three').first);
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Remove from favourites'));
      await t.pump();
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('Favourites'), findsNothing);
    });

    testWidgets('long press opens the favourites menu', (t) async {
      await pumpShell(t);
      await t.longPress(find.text('Split an amount'));
      await t.pumpAndSettle();
      await t.tap(find.text('Add to favourites'));
      await t.pumpAndSettle();
      expect(find.text('Favourites'), findsOneWidget);

      await t.longPress(find.text('Split an amount').last);
      await t.pumpAndSettle();
      expect(find.text('Remove from favourites'), findsOneWidget);
      await t.tap(find.text('Remove from favourites'));
      await t.pumpAndSettle();
      expect(find.text('Favourites'), findsNothing);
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

    for (final id in ['price-change', 'split', 'rule-of-three', 'loan-emi']) {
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
