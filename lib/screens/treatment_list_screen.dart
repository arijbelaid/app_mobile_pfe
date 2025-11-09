import 'package:flutter/material.dart';
import 'package:medicavie_patient_app/screens/login_screen.dart';
import 'package:medicavie_patient_app/screens/models/medication.dart';
import 'package:medicavie_patient_app/screens/widgets/app_drawer.dart';
import 'package:medicavie_patient_app/services/auth_service.dart';
import 'package:medicavie_patient_app/services/medication_service.dart';
import 'package:medicavie_patient_app/screens/add_edit_treatment_screen.dart'; // Create this screen

class TreatmentListScreen extends StatefulWidget {
  static const String routeName = '/treatment';
  const TreatmentListScreen({super.key});

  @override
  State<TreatmentListScreen> createState() => _TreatmentListScreenState();
}

class _TreatmentListScreenState extends State<TreatmentListScreen> {
  final MedicationService _medicationService = MedicationService();
  final AuthService _authService = AuthService();
  late Future<List<Medication>> _medicationsFuture;

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  void _loadMedications() {
    setState(() {
      _medicationsFuture = _medicationService.getMedications();
    });
  }

  void _navigateToAddEditScreen([Medication? medication]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditTreatmentScreen(medication: medication),
      ),
    );
    if (result == true) {
      // true indicates a save/update happened
      _loadMedications();
    }
  }

  void _deleteMedication(int medicationId) async {
    try {
      bool success = await _medicationService.deleteMedication(medicationId);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Traitement supprimé avec succès')),
        );
        _loadMedications();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Échec de la suppression du traitement')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Traitements'),
        centerTitle: true,
        backgroundColor: const Color(0xFF00A8E8),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF00A8E8), Color(0xFF007EA7)],
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: AppDrawer(onLogout: _logout),
      body: FutureBuilder<List<Medication>>(
        future: _medicationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucun traitement ajouté.'));
          }

          final medications = snapshot.data!;
          return ListView.builder(
            itemCount: medications.length,
            itemBuilder: (context, index) {
              final medication = medications[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading:
                      const Icon(Icons.medication, color: Colors.blueAccent),
                  title: Text(medication.medicationName,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(medication.scheduleSummary),
                      if (medication.currentInventory != null)
                        Text(
                            'Inventaire: ${medication.currentInventory} ${medication.unit} (${medication.daysLeftEstimation} restants)'),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _navigateToAddEditScreen(medication);
                      } else if (value == 'delete') {
                        _showDeleteConfirmationDialog(medication);
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Text('Modifier'),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Supprimer'),
                      ),
                    ],
                  ),
                  onTap: () => _navigateToAddEditScreen(
                      medication), // Or a detail screen
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddEditScreen(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }

  Future<void> _showDeleteConfirmationDialog(Medication medication) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                    'Voulez-vous vraiment supprimer le traitement "${medication.medicationName}"?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Supprimer'),
              onPressed: () {
                Navigator.of(context).pop();
                if (medication.id != null) {
                  _deleteMedication(medication.id!);
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }
}
