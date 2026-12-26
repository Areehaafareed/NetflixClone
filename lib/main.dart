import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/firebase_options.dart';
import 'package:netflix_app/screens/auth_gate.dart';
import 'package:netflix_app/services/firebase_account_backend.dart';
import 'package:netflix_app/services/session.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp(startUp: _startUp));
}

/// Connects to Firebase when it is set up, then finds the signed-in account.
Future<void> _startUp() async {
  const options = firebaseOptions;
  if (options != null) {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: options);
    Session.instance.backend = FirebaseAccountBackend();
  }
  await Session.instance.restore();
}

class MyApp extends StatelessWidget {
  final Future<void> Function() startUp;

  const MyApp({super.key, required this.startUp});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Nightreel',
      theme: buildAppTheme(),
      home: AuthGate(startUp: startUp),
    );
  }
}
