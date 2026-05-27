library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets(
      'AppDrawer: shows Quiz App title, My Quizzes, New Quiz when opened',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    expect(find.text('Quiz App'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'My Quizzes'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'New Quiz'), findsOneWidget);
  });

  testWidgets('AppDrawer: shows Sign In and Sign Up tiles when not signed in',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    expect(find.widgetWithText(ListTile, 'Sign In'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign Up'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign Out'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Profile'), findsNothing);
  });

  testWidgets(
      'AppDrawer: shows display name, Profile, Sign Out when signed in',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    final fakeAuth = FakeFirebaseAuth();
    await pumpHomeAndOpenDrawerSignedIn(tester,
        local: local, cloud: cloud, fakeAuth: fakeAuth, displayName: 'Alice');

    expect(find.text('Alice'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Profile'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign Out'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Sign In'), findsNothing);
  });

  testWidgets('AppDrawer: shows email when signed in without display name',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    final fakeAuth = FakeFirebaseAuth();
    await pumpHomeAndOpenDrawerSignedIn(tester,
        local: local,
        cloud: cloud,
        fakeAuth: fakeAuth,
        email: 'alice@example.com');

    expect(find.text('alice@example.com'), findsOneWidget);
  });

  testWidgets('AppDrawer: Sign Out closes drawer and signs user out',
      (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    final fakeAuth = FakeFirebaseAuth();
    await pumpHomeAndOpenDrawerSignedIn(tester,
        local: local, cloud: cloud, fakeAuth: fakeAuth, displayName: 'Alice');

    await tester.tap(find.widgetWithText(ListTile, 'Sign Out'));
    await tester.pumpAndSettle();

    await openDrawer(tester);
    expect(find.widgetWithText(ListTile, 'Sign In'), findsOneWidget);
  });

  testWidgets('AppDrawer: Sign In tile opens auth dialog', (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    await tester.tap(find.widgetWithText(ListTile, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
  });

  testWidgets('AppDrawer: Sign Up tile opens auth dialog', (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    await tester.tap(find.widgetWithText(ListTile, 'Sign Up'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Sign Up'), findsWidgets);
  });

  testWidgets('AppDrawer: Cancel button dismisses auth dialog', (tester) async {
    final (local, cloud) = makeMocks();
    stubEmpty(local, cloud);
    await pumpHome(tester, local: local, cloud: cloud);
    await openDrawer(tester);

    await tester.tap(find.widgetWithText(ListTile, 'Sign In'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
  });
}
