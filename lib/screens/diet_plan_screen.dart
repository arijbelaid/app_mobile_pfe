import 'package:flutter/material.dart';
import '../services/appointment_service.dart';
import '../services/auth_service.dart';
import '../models/diet_plan_model.dart';
import 'login_screen.dart';
import 'widgets/app_drawer.dart';

class DietPlanScreen extends StatefulWidget {
  const DietPlanScreen({super.key});

  @override
  State<DietPlanScreen> createState() => _DietPlanScreenState();
}

class _DietPlanScreenState extends State<DietPlanScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  final AuthService _authService = AuthService();
  Future<DietPlan?>? _dietPlanFuture;

  @override
  void initState() {
    super.initState();
    _loadDietPlan();
  }

  void _loadDietPlan() {
    setState(() {
      _dietPlanFuture = _appointmentService.fetchDietPlan();
    });
  }

  Future<void> _handleLogout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  void _refreshDietPlan() {
    _loadDietPlan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Plan Nutritionnel'),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4DB6AC), Color(0xFF26A69A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshDietPlan,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      drawer: AppDrawer(onLogout: _handleLogout),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0F2F1), Color(0xFFB2DFDB)],
          ),
        ),
        child: FutureBuilder<DietPlan?>(
          future: _dietPlanFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingState();
            } else if (snapshot.hasError) {
              if (snapshot.error.toString().contains('Patient non connecté') ||
                  snapshot.error.toString().contains('Session expirée')) {
                WidgetsBinding.instance
                    .addPostFrameCallback((_) => _handleLogout());
              }
              return _buildErrorState(snapshot);
            } else if (!snapshot.hasData || snapshot.data == null) {
              return _buildEmptyState();
            }

            final dietPlan = snapshot.data!;
            return _buildDietPlanContent(dietPlan);
          },
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4DB6AC)),
          ),
          const SizedBox(height: 20),
          Text(
            'Chargement de votre plan nutritionnel...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.teal[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Icon(
            Icons.restaurant,
            size: 60,
            color: Colors.teal[200],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(AsyncSnapshot<DietPlan?> snapshot) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Oups ! Quelque chose s\'est mal passé',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Erreur : ${snapshot.error}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _refreshDietPlan,
              icon: const Icon(Icons.refresh),
              label: const Text("Réessayer"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4DB6AC),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.no_food,
              size: 80,
              color: Colors.teal[300],
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucun Plan Nutritionnel Trouvé',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Votre plan nutritionnel personnalisé apparaîtra ici une fois attribué.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              onPressed: _refreshDietPlan,
              label: const Text("Actualiser"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4DB6AC),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            const SizedBox(height: 20),
            Icon(
              Icons.set_meal,
              size: 100,
              color: Colors.teal[200],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDietPlanContent(DietPlan dietPlan) {
    return RefreshIndicator(
      onRefresh: () async => _refreshDietPlan(),
      backgroundColor: Colors.white,
      color: const Color(0xFF4DB6AC),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Doctor Info Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.teal[50],
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.medical_services,
                            size: 28,
                            color: Color(0xFF4DB6AC),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Prescrit par :',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.teal,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(left: 54.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dietPlan.doctorName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            dietPlan.doctorSpecialty,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.teal[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Timeline Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildTimelineItem(
                      icon: Icons.calendar_today,
                      title: 'Créé le',
                      value: dietPlan.formattedCreationDate,
                      color: Colors.orange[400]!,
                    ),
                    const Divider(height: 24, thickness: 1),
                    _buildTimelineItem(
                      icon: Icons.play_circle_fill,
                      title: 'Date de Début',
                      value: dietPlan.formattedStartDate,
                      color: Colors.green[500]!,
                    ),
                    const Divider(height: 24, thickness: 1),
                    _buildTimelineItem(
                      icon: Icons.stop_circle,
                      title: 'Date de Fin',
                      value: dietPlan.formattedEndDate,
                      color: Colors.red[400]!,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Diet Details Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.restaurant,
                          size: 28,
                          color: Colors.teal[600],
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Détails du Plan Nutritionnel',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.teal[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        dietPlan.planDetails,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                    ),
                    if (dietPlan.planDetails.length > 200)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: const Text(
                            'Lire la suite',
                            style: TextStyle(
                              color: Color(0xFF4DB6AC),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nutrition Tips Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          size: 28,
                          color: Colors.amber[600],
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Conseils Nutritionnels',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildTipItem(
                      'Restez Hydraté(e)',
                      'Buvez au moins 8 verres d\'eau par jour',
                      Icons.local_drink,
                      Colors.blue[400]!,
                    ),
                    _buildTipItem(
                      'Repas Équilibrés',
                      'Incluez des protéines, des glucides et de bonnes graisses dans chaque repas',
                      Icons.balance,
                      Colors.green[400]!,
                    ),
                    _buildTipItem(
                      'Horaires Réguliers',
                      'Mangez à des heures régulières chaque jour',
                      Icons.access_time,
                      Colors.orange[400]!,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 28, color: color),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTipItem(
    String title,
    String description,
    IconData icon,
    Color iconColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 24, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.teal[800],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
