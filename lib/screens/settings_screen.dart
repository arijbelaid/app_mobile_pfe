import 'package:flutter/material.dart';
// For a real implementation, you would import your theme provider and localization service/provider
// For example:
// import 'package:provider/provider.dart';
// import '../providers/theme_provider.dart'; // Your theme provider
// import '../providers/locale_provider.dart'; // Your locale provider
// import 'package:flutter_gen/gen_l10n/app_localizations.dart'; // For actual localization

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // --- Placeholder state values ---
  // In a real app, these would be managed by a state management solution (Provider, Riverpod, BLoC, etc.)
  // and persisted (e.g., using shared_preferences).

  // Theme setting
  bool _isDarkModeEnabled = false; // Default to light mode

  // Language setting
  String _selectedLanguageCode =
      'fr'; // Default to French ('en', 'fr', 'es', etc.)
  final List<Map<String, String>> _supportedLanguages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'fr', 'name': 'Français'},
    {'code': 'es', 'name': 'Español'},
    // Add more supported languages here
  ];

  @override
  void initState() {
    super.initState();
    // In a real app, load saved preferences here:
    // _loadPreferences();
  }

  // Future<void> _loadPreferences() async {
  //   // Example:
  //   // final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
  //   // final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
  //   // setState(() {
  //   //   _isDarkModeEnabled = themeProvider.isDarkMode;
  //   //   _selectedLanguageCode = localeProvider.currentLocale.languageCode;
  //   // });
  // }

  void _showSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // For actual localization, you'd use:
    // final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'), // Settings
        flexibleSpace: Container(
          // Consistent AppBar style
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blueAccent.shade200, Colors.blueAccent.shade700],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        children: <Widget>[
          _buildSectionTitle(context, 'Apparence'), // Appearance
          SwitchListTile(
            title: const Text('Thème sombre'), // Dark Theme
            secondary: Icon(
              _isDarkModeEnabled ? Icons.dark_mode : Icons.light_mode,
              color: Theme.of(context).colorScheme.primary,
            ),
            value: _isDarkModeEnabled,
            onChanged: (bool value) {
              setState(() {
                _isDarkModeEnabled = value;
                // In a real app, call your theme provider:
                // Provider.of<ThemeProvider>(context, listen: false).setTheme(value ? ThemeMode.dark : ThemeMode.light);
                _showSnackbar(
                    'Thème ${value ? "sombre activé" : "clair activé"} (simulation)');
              });
            },
            activeColor: Theme.of(context).colorScheme.primary,
          ),
          const Divider(),

          _buildSectionTitle(context, 'Langue'), // Language
          ListTile(
            leading: Icon(Icons.language,
                color: Theme.of(context).colorScheme.primary),
            title: const Text('Langue de l\'application'), // App Language
            trailing: DropdownButton<String>(
              value: _selectedLanguageCode,
              underline: const SizedBox(), // Remove default underline
              icon: Icon(Icons.arrow_drop_down,
                  color: Theme.of(context).colorScheme.secondary),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedLanguageCode = newValue;
                    // In a real app, call your locale provider:
                    // Provider.of<LocaleProvider>(context, listen: false).setLocale(Locale(newValue));
                    final selectedLangName = _supportedLanguages
                        .firstWhere((lang) => lang['code'] == newValue)['name'];
                    _showSnackbar(
                        'Langue changée en $selectedLangName (simulation)');
                  });
                }
              },
              items: _supportedLanguages.map<DropdownMenuItem<String>>(
                  (Map<String, String> language) {
                return DropdownMenuItem<String>(
                  value: language['code']!,
                  child: Text(language['name']!),
                );
              }).toList(),
            ),
          ),
          const Divider(),

          _buildSectionTitle(context, 'Compte'), // Account
          ListTile(
            leading: Icon(Icons.person_outline,
                color: Theme.of(context).colorScheme.primary),
            title: const Text('Modifier le profil'), // Edit Profile
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigate to Edit Profile Screen
              _showSnackbar('Page de modification du profil (à implémenter)');
            },
          ),
          ListTile(
            leading: Icon(Icons.lock_outline,
                color: Theme.of(context).colorScheme.primary),
            title: const Text('Changer le mot de passe'), // Change Password
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigate to Change Password Screen
              _showSnackbar(
                  'Page de changement de mot de passe (à implémenter)');
            },
          ),
          const Divider(),

          _buildSectionTitle(context, 'Autres'), // Other
          ListTile(
            leading: Icon(Icons.notifications_outlined,
                color: Theme.of(context).colorScheme.primary),
            title: const Text(
                'Préférences de notification'), // Notification Preferences
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigate to Notification Preferences Screen
              _showSnackbar(
                  'Page des préférences de notification (à implémenter)');
            },
          ),
          ListTile(
            leading: Icon(Icons.help_outline,
                color: Theme.of(context).colorScheme.primary),
            title: const Text('Aide et Support'), // Help & Support
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigate to Help Screen or show a support dialog/link
              _showSnackbar('Page d\'aide et support (à implémenter)');
            },
          ),
          ListTile(
            leading: Icon(Icons.info_outline,
                color: Theme.of(context).colorScheme.primary),
            title: const Text('À propos de l\'application'), // About the App
            onTap: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text('À propos de MedicaVie Patient'),
                    content: const SingleChildScrollView(
                      child: ListBody(
                        children: <Widget>[
                          Text('Version: 1.0.0'),
                          Text('Développé avec Passion.'),
                          // Add more info if needed
                        ],
                      ),
                    ),
                    actions: <Widget>[
                      TextButton(
                        child: const Text('Fermer'),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
