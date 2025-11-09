// lib/screens/initial_splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'onboarding_screen.dart'; // Your onboarding screen

class InitialSplashScreen extends StatefulWidget {
  const InitialSplashScreen({super.key});

  @override
  State<InitialSplashScreen> createState() => _InitialSplashScreenState();
}

class _InitialSplashScreenState extends State<InitialSplashScreen>
    with TickerProviderStateMixin {
  // For the initial circle
  late AnimationController _circleAnimController;
  late Animation<double> _circleScaleAnimation;
  late Animation<double> _circleFadeAnimation;

  // For the drop in the logo
  late AnimationController _dropAnimController;
  late Animation<Offset> _dropSlideAnimation; // For the falling motion
  late Animation<double> _dropOpacityAnimation; // To fade it in as it falls

  bool _showLogo = false;
  final Duration _circleDuration = const Duration(milliseconds: 700);
  final Duration _logoDisplayDuration = const Duration(milliseconds: 1400);
  final Duration _dropAnimationDelay = const Duration(milliseconds: 150);
  final Duration _dropAnimationDuration = const Duration(milliseconds: 800);

  // Define the primary color for the splash screens
  final Color _primarySplashColor = const Color(0xFF00796B); // Teal color

  @override
  void initState() {
    super.initState();

    // Circle Animations
    _circleAnimController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _circleScaleAnimation = Tween<double>(begin: 0.1, end: 1.0).animate(
      CurvedAnimation(parent: _circleAnimController, curve: Curves.easeOutBack),
    );
    _circleFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _circleAnimController, curve: Curves.easeIn),
    );

    // Drop Animations (for the logo)
    _dropAnimController = AnimationController(
      duration: _dropAnimationDuration,
      vsync: this,
    );

    _dropSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -12.0), // Start significantly above
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _dropAnimController,
        curve: Curves.bounceOut, // Bouncy landing
      ),
    );

    _dropOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _dropAnimController,
        curve: const Interval(0.2, 0.8,
            curve: Curves.easeIn), // Fade in during mid-fall
      ),
    );

    _startSequence();
  }

  Future<void> _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;

    _circleAnimController.forward();
    await Future.delayed(_circleDuration);
    if (!mounted) return;

    setState(() {
      _showLogo = true;
    });

    await Future.delayed(_dropAnimationDelay);
    if (!mounted) return;
    _dropAnimController.forward();

    await Future.delayed(_logoDisplayDuration - _dropAnimationDelay);
    if (!mounted) return;

    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) =>
          const OnboardingScreen(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const beginWhiteScreen = Offset(1.0, 0.0);
        const endWhiteScreen = Offset.zero;
        var whiteScreenTween =
            Tween(begin: beginWhiteScreen, end: endWhiteScreen)
                .chain(CurveTween(curve: Curves.easeOut));
        return SlideTransition(
          position: animation.drive(whiteScreenTween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    ));
  }

  @override
  void dispose() {
    _circleAnimController.dispose();
    _dropAnimController.dispose();
    super.dispose();
  }

  Widget _buildCircleSplash() {
    return Container(
      color: Colors.white, // Initial screen background
      child: Center(
        child: FadeTransition(
          opacity: _circleFadeAnimation,
          child: ScaleTransition(
            scale: _circleScaleAnimation,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.6,
              height: MediaQuery.of(context).size.width * 0.6,
              decoration: BoxDecoration(
                  color: _primarySplashColor, // Use the defined teal color
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _primarySplashColor
                          .withOpacity(0.3), // Shadow with teal tint
                      blurRadius: 20,
                      spreadRadius: 5,
                    )
                  ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSplash() {
    return Container(
      color: _primarySplashColor, // Background for the logo screen (teal)
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Stack to position the falling drop
            // The Stack itself will implicitly size to fit the drop once it's visible
            // or you can give it a specific size if needed for layout.
            // For a single centered item, this setup is fine.
            Stack(
              alignment: Alignment.center,
              // clipBehavior: Clip.hardEdge, // Optional: ensures clipping if drop animates unexpectedly
              children: [
                // The cross icon has been removed.

                // The Animated Drop
                SlideTransition(
                  position: _dropSlideAnimation,
                  child: FadeTransition(
                    opacity: _dropOpacityAnimation,
                    child: const Icon(
                      Icons.water_drop,
                      color: Colors.white,
                      size: 38, // Larger drop size
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10), // Space between drop and text
            Text(
              "Medicavie", // Consider changing if app name is different now
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(
            milliseconds: 300), // Fade duration between circle and logo screens
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: _showLogo ? _buildLogoSplash() : _buildCircleSplash(),
      ),
    );
  }
}
