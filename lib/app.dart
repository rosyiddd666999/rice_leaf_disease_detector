import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'config.dart';
import 'pages/splash_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

enum _AppScreen { splash, onboarding, login, home }

class RiceApp extends StatefulWidget {
  const RiceApp({super.key});

  @override
  State<RiceApp> createState() => _RiceAppState();
}

class _RiceAppState extends State<RiceApp> {
  final _googleSignIn = GoogleSignIn.instance;

  GoogleSignInAccount? _user;
  _AppScreen _screen = _AppScreen.splash;
  bool _onboardingDone = false; // In real app, save this to SharedPreferences

  @override
  void initState() {
    super.initState();
    AppConfig.checkConfig();

    _googleSignIn
        .initialize(
          clientId:
              '335837829252-giohs3ghuo01nbpmegatd5i2eendjbpb.apps.googleusercontent.com',
          serverClientId:
              '335837829252-e8i8g9eg11hndljgmdb6ovb40ukaq1l2.apps.googleusercontent.com',
        )
        .then((_) {
          _googleSignIn.authenticationEvents
              .listen(_handleAuthEvent)
              .onError((e) => debugPrint('Auth error: $e'));

          _googleSignIn.attemptLightweightAuthentication();
        });
  }

  Future<void> _handleAuthEvent(GoogleSignInAuthenticationEvent event) async {
    final GoogleSignInAccount? user = switch (event) {
      GoogleSignInAuthenticationEventSignIn() => event.user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };

    setState(() {
      _user = user;
      // If already on home and user signs out → go to login
      if (user == null && _screen == _AppScreen.home) {
        _screen = _AppScreen.login;
      }
      // If user signs in → go to home
      if (user != null) {
        _screen = _AppScreen.home;
      }
    });
  }

  void _onSplashDone() {
    setState(() {
      // If user is already signed in (silent auth), go directly to home
      if (_user != null) {
        _screen = _AppScreen.home;
      } else if (!_onboardingDone) {
        _screen = _AppScreen.onboarding;
      } else {
        _screen = _AppScreen.login;
      }
    });
  }

  void _onOnboardingDone() {
    setState(() {
      _onboardingDone = true;
      _screen = _AppScreen.login;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: switch (_screen) {
        _AppScreen.splash => SplashPage(
          key: const ValueKey('splash'),
          onDone: _onSplashDone,
        ),
        _AppScreen.onboarding => OnboardingPage(
          key: const ValueKey('onboarding'),
          onDone: _onOnboardingDone,
        ),
        _AppScreen.login => LoginPage(
          key: const ValueKey('login'),
          googleSignIn: _googleSignIn,
        ),
        _AppScreen.home => HomePage(
          key: const ValueKey('home'),
          user: _user!,
          googleSignIn: _googleSignIn,
        ),
      },
    );
  }
}
