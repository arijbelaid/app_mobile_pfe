// lib/widgets/onboarding_page_content.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OnboardingPageData {
  final IconData icon; // Changed from imagePath to icon
  final String title;
  final String description;
  final Color iconColor; // Optional: color for the icon

  OnboardingPageData({
    required this.icon, // Changed
    required this.title,
    required this.description,
    this.iconColor = const Color(0xFFD32F2F), // Default to RedDrop red
  });
}

class OnboardingPageContent extends StatelessWidget {
  final OnboardingPageData data;

  const OnboardingPageContent({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SizedBox(height: MediaQuery.of(context).size.height * 0.1),
          Expanded(
            flex: 3,
            child: Container(
              // Optional: Add a circular background or frame for the icon
              padding:
                  const EdgeInsets.all(20), // Add some padding around the icon
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: data.iconColor
                    .withOpacity(0.1), // Light background for the icon
              ),
              child: Icon(
                data.icon,
                size: 120, // Adjust icon size as needed
                color: data.iconColor, // Use the icon color from data
              ),
            ),
          ),
          const SizedBox(height: 30),
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  data.description,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: MediaQuery.of(context).size.height * 0.05),
        ],
      ),
    );
  }
}
