library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('QuizBuilder: Save button disabled until title + question added',
      (tester) async {
    final (local, cloud) = makeMocks();
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: quizBuilderRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save Quiz'))
          .onPressed,
      isNull,
    );

    await tester.enterText(find.byType(TextField).at(0), 'My Test Quiz');
    await tester.pump();
    // Still disabled — no questions yet.
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save Quiz'))
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('Add Question'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(3), 'What is 2+2?');
    await tester.enterText(find.byType(TextField).at(4), '4');
    await tester.enterText(find.byType(TextField).at(5), '3');
    await tester.enterText(find.byType(TextField).at(6), '5');
    await tester.enterText(find.byType(TextField).at(7), '6');
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save Quiz'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('QuizBuilder: deleting a question removes it from the list',
      (tester) async {
    final (local, cloud) = makeMocks();
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: quizBuilderRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Question'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(3), 'Capital of France?');
    await tester.enterText(find.byType(TextField).at(4), 'Paris');
    await tester.enterText(find.byType(TextField).at(5), 'London');
    await tester.enterText(find.byType(TextField).at(6), 'Berlin');
    await tester.enterText(find.byType(TextField).at(7), 'Madrid');
    await tester.pump();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Capital of France?'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Capital of France?'), findsNothing);
    expect(find.text('No questions yet. Add one above.'), findsOneWidget);
  });

  testWidgets('QuizBuilder: timer shows error text for value over 300',
      (tester) async {
    final (local, cloud) = makeMocks();
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: quizBuilderRouter()),
      localRepo: local,
      cloudRepo: cloud,
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(2), '301');
    await tester.pump();

    expect(find.text('Max 300 seconds'), findsOneWidget);
  });

  testWidgets('QuizBuilder: shows cloud/local toggle when signed in',
      (tester) async {
    final (local, cloud) = makeMocks();
    final fakeAuth = FakeFirebaseAuth();
    await tester.pumpWidget(withProviders(
      child: MaterialApp.router(routerConfig: quizBuilderRouter()),
      localRepo: local,
      cloudRepo: cloud,
      auth: fakeAuth,
    ));
    await tester.pump();

    fakeAuth.emitUser(FakeUser(displayName: 'Alice'));
    await tester.pumpAndSettle();

    expect(find.byType(SwitchListTile), findsOneWidget);
    expect(find.text('Save Locally'), findsOneWidget);
  });
}
