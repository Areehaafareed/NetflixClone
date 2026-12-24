import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/screens/splash_screen.dart';
import 'package:netflix_app/services/my_list_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MyListService.instance.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Netflix',
      theme: buildAppTheme(),
      home: const SplashScreen(),
    );
  }
}
