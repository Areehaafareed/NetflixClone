import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflix_app/screens/auth_gate.dart';
import 'package:netflix_app/screens/sign_in_screen.dart';
import 'package:netflix_app/screens/splash_screen.dart';
import 'package:netflix_app/services/local_account_backend.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/widgets/status_views.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Session.instance.backend = LocalAccountBackend(hashRounds: 10);
    await Session.instance.signOut();
  });

  Future<void> open(WidgetTester tester, Future<void> Function() startUp) =>
      tester.pumpWidget(MaterialApp(home: AuthGate(startUp: startUp)));

  testWidgets("the opening plays, then makes way for the app", (tester) async {
    await open(tester, () async {});
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SignInScreen), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets("the logo stays while the account is loading", (tester) async {
    final account = Completer<void>();
    await open(tester, () => account.future);
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);

    account.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets("a failed start shows the error, and can be retried",
      (tester) async {
    var tries = 0;
    await open(tester, () async {
      if (tries++ == 0) throw "offline";
    });
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(ErrorView), findsOneWidget);

    tester.widget<ErrorView>(find.byType(ErrorView)).onRetry!();
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets("reduced motion skips the opening", (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    await open(tester, () async {});
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.byType(SplashScreen), findsNothing);
  });
}
