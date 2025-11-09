// lib/screens/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart'; // Votre LoginScreen
import '../widgets/onboarding_page_content.dart';

// Définir la couleur principale pour cet écran
const Color _primaryOnboardingColor = Color(0xFF00796B); // Couleur sarcelle

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // --- CONTENU MIS À JOUR EN FRANÇAIS POUR LE SUIVI DES MALADIES CHRONIQUES ---
  final List<OnboardingPageData> _onboardingPages = [
    OnboardingPageData(
      icon: Icons
          .health_and_safety_outlined, // Icône représentant la santé/le contrôle
      title: "Prenez le Contrôle de Votre Santé",
      description:
          "Surveillez facilement vos maladies chroniques, comprenez vos tendances et prenez des décisions éclairées pour une vie plus saine.",
      iconColor: _primaryOnboardingColor,
    ),
    OnboardingPageData(
      icon: Icons.insights_outlined, // Icône représentant le suivi/les aperçus
      title: "Suivez vos Symptômes & Obtenez des Aperçus",
      description:
          "Enregistrez vos symptômes, médicaments et facteurs de style de vie. Visualisez vos progrès et obtenez des informations précieuses sur votre bien-être.",
      iconColor: _primaryOnboardingColor,
    ),
    OnboardingPageData(
      icon: Icons
          .support_agent_outlined, // Icône représentant le soutien/partenariat
      title: "Votre Partenaire Bien-être",
      description:
          "Gérez votre maladie chronique avec un outil de soutien conçu pour vous aider à maintenir le cap et à vivre pleinement votre vie, chaque jour.",
      iconColor: _primaryOnboardingColor,
    ),
  ];
  // --- FIN DU CONTENU MIS À JOUR ---

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_onboardingPages.length, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          height: 8.0,
          width: _currentPage == index ? 24.0 : 8.0,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? _primaryOnboardingColor // Couleur de l'indicateur actif
                : Colors.white.withOpacity(0.5), // Indicateur inactif
            borderRadius: BorderRadius.circular(12),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.white, // Arrière-plan principal pour le contenu de la page
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _onboardingPages.length,
                onPageChanged: (int page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                itemBuilder: (context, index) {
                  return OnboardingPageContent(data: _onboardingPages[index]);
                },
              ),
            ),
            Container(
              height: 100,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              decoration: const BoxDecoration(
                color:
                    _primaryOnboardingColor, // Couleur de la barre inférieure
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(35.0),
                  topRight: Radius.circular(35.0),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  TextButton(
                    onPressed: _navigateToLogin,
                    child: Text(
                      'PASSER', // Texte du bouton "SKIP" en français
                      style: GoogleFonts.poppins(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  _buildPageIndicator(),
                  TextButton(
                    onPressed: () {
                      if (_currentPage < _onboardingPages.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _navigateToLogin();
                      }
                    },
                    style: TextButton.styleFrom(
                      backgroundColor:
                          Colors.white, // L'arrière-plan du bouton reste blanc
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                    ),
                    child: Text(
                      _currentPage == _onboardingPages.length - 1
                          ? 'COMMENCER' // Texte du bouton "GET STARTED" en français
                          : 'SUIVANT', // Texte du bouton "NEXT" en français
                      style: GoogleFonts.poppins(
                          color:
                              _primaryOnboardingColor, // Couleur du texte du bouton
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
