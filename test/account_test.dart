import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/free_title.dart';
import 'package:netflix_app/model/plan.dart';
import 'package:netflix_app/model/title_details.dart';
import 'package:netflix_app/screens/plan_screen.dart';
import 'package:netflix_app/screens/profiles_screen.dart';
import 'package:netflix_app/screens/sign_in_screen.dart';
import 'package:netflix_app/services/account_backend.dart';
import 'package:netflix_app/services/free_catalog.dart';
import 'package:netflix_app/services/local_account_backend.dart';
import 'package:netflix_app/services/my_list_service.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/services/watch_progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

FreeTitle free(String name) =>
    FreeCatalog.all.firstWhere((t) => t.movie.title == name);

void main() {
  final session = Session.instance;
  final watchLater = MyListService.instance;
  final progress = WatchProgressService.instance;
  final sintel = free("Sintel");
  final series = free("Caminandes");

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    session.backend = LocalAccountBackend(hashRounds: 10);
    await session.signOut();
  });

  Future<void> signUpWith(Plan plan) async {
    await session.signUp("Me@Example.com ", "password1");
    await session.setPlan(plan);
    await session.addProfile("Ann", 0);
    await session.openProfile(session.account!.profiles.first);
  }

  group("accounts", () {
    test("go through plan and profile before watching", () async {
      expect(session.stage, SessionStage.signedOut);
      await session.signUp("me@example.com", "password1");
      expect(session.stage, SessionStage.choosingPlan);
      await session.setPlan(Plan.basic);
      expect(session.stage, SessionStage.choosingProfile);
      await session.addProfile("Ann", 0);
      await session.openProfile(session.account!.profiles.first);
      expect(session.stage, SessionStage.watching);
    });

    test("stay signed in, and can sign in again", () async {
      await signUpWith(Plan.premium);
      await session.restore();
      expect(session.account!.plan, Plan.premium);

      await session.signOut();
      await session.restore();
      expect(session.stage, SessionStage.signedOut);

      await session.signIn("me@example.com", "password1");
      expect(session.account!.profiles.single.name, "Ann");
    });

    test("reject a wrong password and a used email", () async {
      await signUpWith(Plan.basic);
      await session.signOut();
      await expectLater(
        session.signIn("me@example.com", "password2"),
        throwsA(isA<AccountException>()),
      );
      await expectLater(
        session.signUp("me@example.com", "password3"),
        throwsA(isA<AccountException>()),
      );
      expect(session.stage, SessionStage.signedOut);
    });

    test("never save the password itself", () async {
      await signUpWith(Plan.basic);
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys()) {
        expect("${prefs.get(key)}", isNot(contains("password1")));
      }
    });
  });

  group("plans", () {
    test("limit profiles, and lock extra ones after a downgrade", () async {
      await signUpWith(Plan.standard);
      await session.addProfile("Ben", 1);
      await session.addProfile("Cem", 2);
      expect(session.canAddProfile, isFalse);

      final second = session.account!.profiles[1];
      await session.openProfile(second);
      await session.setPlan(Plan.basic);
      expect(session.canOpen(second), isFalse);
      expect(session.account!.profiles, hasLength(3));
      expect(session.stage, SessionStage.choosingProfile);
    });

    test("limit picture quality and Premium films", () {
      final charge = free("Charge");
      expect(Plan.standard.includes(charge.minPlan), isFalse);
      expect(Plan.premium.includes(charge.minPlan), isTrue);
      expect(
        charge.episodes.first.qualitiesFor(Plan.premium).first,
        VideoQuality.ultraHd,
      );
      expect(
        sintel.episodes.first.qualitiesFor(Plan.basic),
        [VideoQuality.sd],
      );
      // Lowest file is used when none is low enough.
      expect(
        charge.episodes.first.qualitiesFor(Plan.basic),
        [VideoQuality.hd],
      );
    });

    test("cancelling goes back to choosing a plan", () async {
      await signUpWith(Plan.basic);
      await session.setPlan(null);
      expect(session.stage, SessionStage.choosingPlan);
    });
  });

  group("lists", () {
    test("belong to one profile and are still there next time", () async {
      await signUpWith(Plan.premium);
      await session.addProfile("Ben", 1);
      final [ann, ben] = session.account!.profiles;

      await watchLater.toggle(sintel.movie);
      await session.openProfile(ben);
      expect(watchLater.items.value, isEmpty);
      await session.openProfile(ann);
      expect(watchLater.contains(sintel.movie), isTrue);

      await session.deleteProfile(ann);
      expect(
        await session.backend.loadList(
          session.account!.id,
          ann.id,
          ProfileList.watchLater,
        ),
        isEmpty,
      );
    });

    test("titles saved before accounts move to the first profile", () async {
      SharedPreferences.setMockInitialValues({
        "my_list": ['{"id": 5, "title": "Old", "media_type": "movie"}'],
      });
      await signUpWith(Plan.basic);
      expect(watchLater.items.value.single.title, "Old");
      session.switchProfile();
      await session.openProfile(session.account!.profiles.first);
      expect(watchLater.items.value.single.title, "Old");
    });

    test("progress resumes, finishes, and moves to the next episode", () async {
      await signUpWith(Plan.basic);
      const length = Duration(seconds: 100);

      await progress.record(
          sintel, 0, const Duration(seconds: 2), length);
      expect(progress.items.value, isEmpty);

      await progress.record(
          sintel, 0, const Duration(seconds: 40), length);
      session.switchProfile();
      await session.openProfile(session.account!.profiles.first);
      expect(progress.find(sintel.movie)!.position.inSeconds, 40);

      await progress.record(sintel, 0, length, length);
      expect(progress.find(sintel.movie), isNull);

      await progress.record(series, 0, length, length);
      expect(progress.find(series.movie)!.episode, 1);
      await progress.record(series, 1, length, length);
      expect(progress.find(series.movie), isNull);
    });
  });

  test("free titles have unique ids and secure addresses", () {
    final ids = FreeCatalog.movies.map((m) => m.id).toSet();
    expect(ids, hasLength(FreeCatalog.all.length));
    for (final video in FreeCatalog.all.expand((t) => t.episodes)) {
      expect(video.files, isNotEmpty);
      expect(video.files.values, everyElement(startsWith("https://")));
    }
  });

  test("pickTrailer prefers the official YouTube trailer", () {
    Map<String, dynamic> video(String key, String type,
            {String site = "YouTube", bool official = false}) =>
        {"key": key, "type": type, "site": site, "official": official};

    expect(pickTrailer(null), isNull);
    expect(pickTrailer([video("a", "Featurette")]), isNull);
    expect(
      pickTrailer([
        video("a", "Teaser", official: true),
        video("b", "Trailer"),
        video("c", "Trailer", official: true),
        video("d", "Trailer", site: "Vimeo", official: true),
      ]),
      "c",
    );
  });

  group("screens fit a small phone with large text:", () {
    Future<void> show(WidgetTester tester, Widget screen) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: screen,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets("sign in checks the fields", (tester) async {
      await show(tester, const SignInScreen());
      await tester.tap(find.text("Sign in"));
      await tester.pump();
      expect(find.text("Enter your password"), findsOneWidget);
    });

    testWidgets("plans", (tester) async {
      // Password hashing runs in a real isolate.
      await tester.runAsync(
        () => session.signUp("me@example.com", "password1"),
      );
      await show(tester, const PlanScreen());
      expect(find.text("Start Standard"), findsOneWidget);
    });

    testWidgets("profiles", (tester) async {
      await tester.runAsync(() => signUpWith(Plan.basic));
      session.switchProfile();
      await show(tester, const ProfilesScreen());
      expect(find.text("Add profile"), findsOneWidget);
    });
  });
}
