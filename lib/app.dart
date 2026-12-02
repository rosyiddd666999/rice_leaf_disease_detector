import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config.dart';
import 'pages/splash_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'services/services.dart';
import 'pages/setup_location_page.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

enum _AppScreen { splash, onboarding, login, setupLocation, home }

class RiceApp extends StatefulWidget {
  const RiceApp({super.key});

  @override
  State<RiceApp> createState() => _RiceAppState();
}

class _RiceAppState extends State<RiceApp> {
  final _googleSignIn = GoogleSignIn.instance;

  GoogleSignInAccount? _user;
  _AppScreen _screen = _AppScreen.splash;
  bool _onboardingDone = false;
  bool _splashDone = false; // splash selesai atau belum

  @override
  void initState() {
    super.initState();
    AppConfig.checkConfig();
    _init();
  }

  Future<void> _init() async {
    // 1. Load SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    _onboardingDone = prefs.getBool('onboarding_done') ?? false;

    // 2. Init Google Sign In & listen events
    await _googleSignIn.initialize(
      clientId: dotenv.env['CLIENT_ID'],
      serverClientId: dotenv.env['SERVER_ID'],
    );

    _googleSignIn.authenticationEvents
        .listen(_handleAuthEvent)
        .onError((e) => debugPrint('Auth error: $e'));
  }

  Future<void> _handleAuthEvent(GoogleSignInAuthenticationEvent event) async {
    final GoogleSignInAccount? user = switch (event) {
      GoogleSignInAuthenticationEventSignIn() => event.user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };

    if (user != null) {
      final apiService = ApiService();

      // Sync user ke DB
      try {
        await apiService.authUser(
          googleId: user.id,
          email: user.email,
          name: user.displayName ?? 'Petani',
        );
      } on ApiException catch (e) {
        debugPrint('Auth API error: ${e.message}');
      }

      // Cek apakah sudah punya lokasi
      var hasLocation = false;
      try {
        final profile = await apiService.getProfile(user.id);
        hasLocation = profile.latitude != null && profile.longitude != null;
      } on ApiException catch (e) {
        debugPrint('Get profile error: ${e.message}');
      }

      setState(() {
        _user = user;
        if (_splashDone) {
          _screen = hasLocation ? _AppScreen.home : _AppScreen.setupLocation;
        }
      });
    } else {
      setState(() {
        _user = null;
        if (_screen == _AppScreen.home) {
          _screen = _AppScreen.login;
        }
      });
    }
  }

  void _onSplashDone() {
    setState(() {
      _splashDone = true;

      if (_user != null) {
        // Sudah login sebelumnya (silent auth berhasil)
        _screen = _AppScreen.home;
      } else if (!_onboardingDone) {
        // Belum pernah onboarding
        _screen = _AppScreen.onboarding;
      } else {
        // Sudah onboarding tapi belum login
        _screen = _AppScreen.login;
      }
    });
  }

  Future<void> _onOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);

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
        _AppScreen.setupLocation => SetupLocationPage(
          key: const ValueKey('setupLocation'),
          user: _user!,
          onDone: () => setState(() => _screen = _AppScreen.home),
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
