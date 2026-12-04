import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:splitly/main.dart';
import 'package:splitly/state/app_state.dart';

void main() {
  testWidgets('home shows groups and opens a group', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const SplitlyApp(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Your groups'), findsOneWidget);
    expect(find.text('Hunza Trip'), findsOneWidget);

    await tester.tap(find.text('Hunza Trip'));
    await tester.pumpAndSettle();
    expect(find.text('Who owes whom'), findsOneWidget);
  });

  testWidgets('can add an expense', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = AppState();

    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: state,
      child: const SplitlyApp(),
    ));
    await tester.pumpAndSettle();
    final before = state.expensesFor(state.groups.first.id).length;

    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Pizza');
    await tester.enterText(find.byType(TextField).at(1), '2400');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(state.expensesFor(state.groups.first.id).length, before + 1);
  });
}
