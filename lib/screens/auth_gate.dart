import 'dart:async';

import 'package:flutter/material.dart';
import 'package:netflix_app/screens/app_navbar_screen.dart';
import 'package:netflix_app/screens/plan_screen.dart';
import 'package:netflix_app/screens/profiles_screen.dart';
import 'package:netflix_app/screens/sign_in_screen.dart';
import 'package:netflix_app/screens/splash_screen.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/widgets/status_views.dart';

/// The app's first page. It follows the session: sign in, then pick a plan,
/// then pick a profile, then browse.
class AuthGate extends StatefulWidget {
  final Future<void> Function() startUp;

  const AuthGate({super.key, required this.startUp});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _session = Session.instance;
  late Future<void> _ready;
  late SessionStage _stage;

  // The splash screen covers the page until its animation has ended.
  late Completer<void> _introEnd;
  late bool _splash;

  @override
  void initState() {
    super.initState();
    _stage = _session.stage;
    _ready = _start();
    _session.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }

  Future<void> _start() {
    _splash = true;
    _introEnd = Completer<void>();
    return Future.wait([widget.startUp(), _introEnd.future]);
  }

  void _onSessionChanged() {
    if (_session.stage == _stage) return;
    // Close pages that belong to the previous stage, such as account settings
    // after signing out.
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _stage = _session.stage);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        final ready = snapshot.connectionState == ConnectionState.done;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (ready) _buildPage(snapshot.error),
            if (_splash)
              SplashScreen(
                key: ObjectKey(_introEnd),
                leaving: ready,
                onIntroEnd: _introEnd.complete,
                onGone: () => setState(() => _splash = false),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPage(Object? error) {
    if (error != null) {
      return Scaffold(
        body: ErrorView(
          message: "Couldn't open your account.\n$error",
          onRetry: () => setState(() {
            _ready = _start();
          }),
        ),
      );
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: switch (_stage) {
        SessionStage.signedOut => const SignInScreen(),
        SessionStage.choosingPlan => const PlanScreen(),
        SessionStage.choosingProfile => const ProfilesScreen(),
        SessionStage.watching =>
          AppNavbarScreen(key: ValueKey(_session.profile?.id)),
      },
    );
  }
}
