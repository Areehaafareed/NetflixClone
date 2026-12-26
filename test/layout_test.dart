import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/model/movie_model.dart';
import 'package:netflix_app/model/plan.dart';
import 'package:netflix_app/screens/account_screen.dart';
import 'package:netflix_app/screens/app_navbar_screen.dart';
import 'package:netflix_app/screens/hot_news_screen.dart';
import 'package:netflix_app/screens/movie_detail_screen.dart';
import 'package:netflix_app/screens/netflix_home_screen.dart';
import 'package:netflix_app/screens/plan_screen.dart';
import 'package:netflix_app/screens/profiles_screen.dart';
import 'package:netflix_app/screens/search_screen.dart';
import 'package:netflix_app/screens/sign_in_screen.dart';
import 'package:netflix_app/services/free_catalog.dart';
import 'package:netflix_app/services/local_account_backend.dart';
import 'package:netflix_app/services/my_list_service.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/services/watch_progress_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const longName =
    "The Extraordinarily Long and Winding Chronicle of Everything, Part Two";

Map<String, dynamic> title(int id) => {
      "id": id,
      "title": longName,
      "overview": "$longName. " * 6,
      "vote_average": 8.4,
      "release_date": "2026-12-26",
    };

/// Answers every TMDB request with the longest text we can expect.
final tmdb = MockClient((request) async {
  final path = request.url.path;
  final Map<String, dynamic> body;
  if (path.endsWith("/list")) {
    body = {
      "genres": [
        {"id": 1, "name": longName},
      ],
    };
  } else if (path.contains("/season/")) {
    body = {
      "episodes": [
        for (var i = 1; i < 4; i++)
          {
            "episode_number": i,
            "season_number": 1,
            "name": longName,
            "overview": longName * 4,
            "runtime": 125,
          },
      ],
    };
  } else if (RegExp(r"/(tv|movie)/\d+$").hasMatch(path)) {
    body = {
      "runtime": 148,
      "genres": [
        for (var i = 0; i < 3; i++) {"name": "Science Fiction and Fantasy"},
      ],
      "seasons": [
        {"season_number": 1, "name": longName},
        {"season_number": 2, "name": "Season 2"},
      ],
      "credits": {
        "cast": [
          for (var i = 0; i < 6; i++) {"name": longName, "character": longName},
        ],
      },
      "recommendations": {
        "results": [title(8), title(9)],
      },
    };
  } else {
    body = {
      "results": [for (var i = 1; i < 6; i++) title(i)],
    };
  }
  return http.Response(
    json.encode(body),
    200,
    headers: {"content-type": "application/json; charset=utf-8"},
  );
});

const phones = {
  "small phone": (Size(320, 568), 1.0),
  "small phone, large text": (Size(320, 568), 2.0),
  "usual phone, large text": (Size(360, 760), 1.3),
  "phone on its side": (Size(640, 320), 1.3),
};

/// Checks that nothing overflows: an overflow fails the test by itself.
void main() {
  final session = Session.instance;

  Future<void> show(WidgetTester tester, Widget screen, (Size, double) phone,
      {double keyboard = 0}) async {
    tester.view.physicalSize = phone.$1;
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    tester.platformDispatcher.textScaleFactorTestValue = phone.$2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester
        .pumpWidget(MaterialApp(theme: buildAppTheme(), home: screen));
    await tester.pumpAndSettle();
  }

  Future<void> scrollThrough(WidgetTester tester) async {
    final page = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    for (var i = 0; i < 40 && page.evaluate().isNotEmpty; i++) {
      await tester.drag(page.first, const Offset(0, -250), warnIfMissed: false);
      await tester.pumpAndSettle();
    }
  }

  Future<void> signUp(WidgetTester tester) => tester.runAsync(() async {
        SharedPreferences.setMockInitialValues({});
        session.backend = LocalAccountBackend(hashRounds: 10);
        await session.signOut();
        await session.signUp("a.very.long.address@a-long-domain.example",
            "password1");
        await session.setPlan(Plan.premium);
        await session.addProfile("Wwwwwwwwwwwwwwww", 0);
        await session.openProfile(session.account!.profiles.first);
        final free = FreeCatalog.all.firstWhere((t) => t.isSeries);
        await WatchProgressService.instance.record(free, 0,
            const Duration(seconds: 40), const Duration(seconds: 100));
        await MyListService.instance.toggle(
          Movie.fromJson(title(7), defaultType: "movie"),
        );
      });

  final screens = <String, Widget Function()>{
    "home": () =>
        const DefaultTabController(length: 4, child: NetflixHomeScreen()),
    "tabs": () => const AppNavbarScreen(),
    "hot news": () => const HotNewsScreen(),
    "account": () => const AccountScreen(),
    "film": () =>
        MovieDetailScreen(movie: Movie.fromJson(title(1), defaultType: "movie")),
    "TV show": () =>
        MovieDetailScreen(movie: Movie.fromJson(title(1), defaultType: "tv")),
    "free series": () => MovieDetailScreen(
        movie: FreeCatalog.all.firstWhere((t) => t.isSeries).movie),
    "plans": () => const PlanScreen(),
    "profiles": () => const ProfilesScreen(),
    "sign in": () => const SignInScreen(),
    "search": () => const SearchScreen(),
  };

  for (final phone in phones.entries) {
    group("fits a ${phone.key}:", () {
      for (final screen in screens.entries) {
        testWidgets(screen.key, (tester) async {
          await signUp(tester);
          await http.runWithClient(() async {
            await show(tester, screen.value(), phone.value);
            await scrollThrough(tester);
          }, () => tmdb);
        });
      }

      testWidgets("choosing another season", (tester) async {
        await signUp(tester);
        await http.runWithClient(() async {
          await show(tester, screens["TV show"]!(), phone.value);
          final picker = find.byIcon(Icons.arrow_drop_down);
          await tester.scrollUntilVisible(picker, 100,
              scrollable: find.byType(Scrollable).first);
          // Away from the page edge, so that the tap reaches it.
          await Scrollable.ensureVisible(tester.element(picker),
              alignment: 0.5);
          await tester.pumpAndSettle();
          await tester.tap(picker);
          await tester.pumpAndSettle();
          await tester.tap(find.text("Season 2").last);
          await tester.pumpAndSettle();
          expect(find.text("Season 2"), findsOneWidget);
        }, () => tmdb);
      });

      testWidgets("typing with the keyboard open", (tester) async {
        await signUp(tester);
        final keyboard = phone.value.$1.height * 0.5;
        await show(tester, const SearchScreen(), phone.value,
            keyboard: keyboard);
        await show(tester, const SignInScreen(), phone.value,
            keyboard: keyboard);
        await show(tester, const ProfilesScreen(), phone.value,
            keyboard: keyboard);
        await tester.ensureVisible(find.text("Add profile"));
        await tester.pumpAndSettle();
        await tester.tap(find.text("Add profile"));
        await tester.pumpAndSettle();
        expect(find.text("Name"), findsOneWidget);
      });
    });
  }
}
