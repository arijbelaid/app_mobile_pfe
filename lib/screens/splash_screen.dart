import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

import 'login_screen.dart';
import 'appointments_screen.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoFadeAnimation;

  late AnimationController _titleController;
  late Animation<Offset> _titleSlideAnimation;
  late Animation<double> _titleFadeAnimation;

  late AnimationController _taglineController;
  late Animation<double> _taglineFadeAnimation;

  final Duration _totalSplashDuration = const Duration(seconds: 13);
  bool _animationsStarted = false;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    );
    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeIn),
    );

    _titleController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _titleSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeOut),
    );
    _titleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeIn),
    );

    _taglineController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _taglineFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _taglineController, curve: Curves.easeIn),
    );

    _startAnimationsAndNavigation();
  }

  Future<void> _startAnimationsAndNavigation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _animationsStarted = true;
    });

    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 1200));
    _titleController.forward();
    await Future.delayed(const Duration(milliseconds: 1000));
    _taglineController.forward();

    Timer(_totalSplashDuration, () {
      if (mounted) {
        _navigateToNextScreen();
      }
    });
  }

  Future<void> _navigateToNextScreen() async {
    final authService = AuthService();
    final bool loggedIn = await authService.isLoggedIn();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) =>
            loggedIn ? const AppointmentsScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _titleController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 🌐 Lottie from network (free healthcare-themed animation)
          Lottie.network(
            'https://lottie.host/2b85a931-01fd-4cf0-bfb4-c98c2030b1c5/3fHKps0EV7.json',
            fit: BoxFit.cover,
            repeat: true,
            errorBuilder: (context, error, _) => const SizedBox(),
          ),

          // Main splash content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_animationsStarted)
                  FadeTransition(
                    opacity: _logoFadeAnimation,
                    child: ScaleTransition(
                      scale: _logoScaleAnimation,
                      child: Image.network(
                        "https://img.freepik.com/vecteurs-libre/illustration-consultation-appel-video-medical_88138-415.jpg",
                        height: screenSize.height * 0.25,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.medical_services_outlined,
                              size: screenSize.height * 0.25,
                              color: Colors.white70);
                        },
                      ),
                    ),
                  )
                else
                  SizedBox(height: screenSize.height * 0.25),
                const SizedBox(height: 30),
                if (_animationsStarted)
                  FadeTransition(
                    opacity: _titleFadeAnimation,
                    child: SlideTransition(
                      position: _titleSlideAnimation,
                      child: Text(
                        'MedicaVie Patient',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 30),
                const SizedBox(height: 15),
                if (_animationsStarted)
                  FadeTransition(
                    opacity: _taglineFadeAnimation,
                    child: Text(
                      'Votre Santé, Notre priorité.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lato(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 20),
                const SizedBox(height: 50),
                if (_animationsStarted)
                  const SizedBox(
                    width: 25,
                    height: 25,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                      strokeWidth: 2.0,
                    ),
                  )
                else
                  const SizedBox(width: 25, height: 25),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
