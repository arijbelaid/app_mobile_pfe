import 'package:flutter/material.dart';
import 'package:medicavie_patient_app/screens/appointments_screen.dart';
import 'package:medicavie_patient_app/screens/diet_plan_screen.dart';
import 'package:medicavie_patient_app/screens/payment_history_screen.dart';
import 'package:medicavie_patient_app/screens/prescriptions_screen.dart';
import 'package:medicavie_patient_app/screens/settings_screen.dart';
import 'package:medicavie_patient_app/screens/treatment_list_screen.dart';


class AppDrawer extends StatelessWidget {
  final Future<void> Function() onLogout;

  const AppDrawer({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blueAccent, Colors.lightBlueAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MedicaVie Patient',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.medical_services,
            text: 'Mon Traitement',
            routeName: '/treatment',
            onTap: () {
              _navigateTo(context, const TreatmentListScreen(), '/treatment');
            },
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.calendar_today_outlined,
            text: 'Mes Rendez-vous',
            routeName: '/appointments',
            onTap: () {
              _navigateTo(context, const AppointmentsScreen(), '/appointments');
            },
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.description_outlined,
            text: 'Mes Ordonnances',
            routeName: '/prescriptions',
            onTap: () {
              _navigateTo(
                  context, const PrescriptionsScreen(), '/prescriptions');
            },
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.restaurant_menu_outlined,
            text: 'Mon Régime Alimentaire',
            routeName: '/diet-plan',
            onTap: () {
              _navigateTo(context, const DietPlanScreen(), '/diet-plan');
            },
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.history_edu_outlined,
            text: 'Historique des Paiements',
            routeName: '/payment-history',
            onTap: () {
              _navigateTo(
                  context, const PaymentHistoryScreen(), '/payment-history');
            },
          ),
          const Divider(thickness: 1),
          _buildDrawerItem(
            context: context,
            icon: Icons.settings_outlined,
            text: 'Paramètres',
            routeName: '/settings',
            onTap: () {
              _navigateTo(context, const SettingsScreen(), '/settings');
            },
          ),
          const Divider(thickness: 1),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.blueGrey[700]),
            title: Text('Déconnexion',
                style: TextStyle(color: Colors.blueGrey[800], fontSize: 16)),
            onTap: () {
              Navigator.pop(context);
              onLogout();
            },
          ),
        ],
      ),
    );
  }

  void _navigateTo(BuildContext context, Widget screen, String routeName) {
    Navigator.pop(context);
    if (ModalRoute.of(context)?.settings.name != routeName) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => screen,
          settings: RouteSettings(name: routeName),
        ),
      );
    }
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String text,
    required GestureTapCallback onTap,
    String? routeName,
  }) {
    final bool isActive =
        routeName != null && ModalRoute.of(context)?.settings.name == routeName;
    final Color activeColor = Colors.blueAccent.shade700;
    final Color inactiveColor = Colors.blueGrey.shade700 ?? Colors.blueGrey;

    return Material(
      color: isActive ? Colors.blueAccent.withOpacity(0.1) : Colors.transparent,
      child: ListTile(
        leading: Icon(icon, color: isActive ? activeColor : inactiveColor),
        title: Text(
          text,
          style: TextStyle(
            color: isActive
                ? activeColor
                : (Colors.blueGrey[800] ?? Colors.black87),
            fontSize: 16,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: onTap,
        selected: isActive,
        selectedTileColor: Colors.blueAccent.withOpacity(0.1),
      ),
    );
  }
}
