import 'package:flutter/material.dart';
import 'package:netflix_app/screens/netflix_home_screen.dart';

class AppNavbarScreen extends StatelessWidget {
  const AppNavbarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        bottomNavigationBar: Container(
          color: Colors.black,
          height: 70,
          child: TabBar(
            tabs: [
              Tab(icon: Icon(Icons.home), text: ("Home")),
              Tab(icon: Icon(Icons.search), text: ("Search")),
              Tab(icon: Icon(Icons.photo_library_outlined), text: ("Hot News")),
            ],
            unselectedLabelColor: Colors.grey,
            labelColor: Colors.white,
            indicatorColor: Colors.transparent,
          ),
        ),
        body: TabBarView(
          children: [NetflixHomeScreen(), Scaffold(), Scaffold()],
        ),
      ),
    );
  }
}
