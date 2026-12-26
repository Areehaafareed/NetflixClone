import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/screens/account_screen.dart';
import 'package:netflix_app/screens/hot_news_screen.dart';
import 'package:netflix_app/screens/netflix_home_screen.dart';
import 'package:netflix_app/screens/search_screen.dart';

class AppNavbarScreen extends StatelessWidget {
  const AppNavbarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        bottomNavigationBar: Container(
          color: AppColors.background,
          height: 72,
          child: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.home), text: "Home"),
              Tab(icon: Icon(Icons.search), text: "Search"),
              Tab(icon: Icon(Icons.photo_library_outlined), text: "Hot News"),
              Tab(icon: Icon(Icons.person_outline), text: "My Nightreel"),
            ],
            labelPadding: EdgeInsets.zero,
            labelStyle: TextStyle(fontSize: 12.5),
            unselectedLabelColor: Colors.grey,
            labelColor: Colors.white,
            indicatorColor: Colors.transparent,
          ),
        ),
        body: const TabBarView(
          // Tabs switch by tapping only, so horizontal poster rows scroll freely.
          physics: NeverScrollableScrollPhysics(),
          children: [
            NetflixHomeScreen(),
            SearchScreen(),
            HotNewsScreen(),
            AccountScreen(),
          ],
        ),
      ),
    );
  }
}
