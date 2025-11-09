import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/appointment_model.dart';
import '../models/prescription_model.dart';
import '../models/diet_plan_model.dart';
import '../models/payment_transaction_model.dart';
import 'auth_service.dart';
import '../config.dart'; // Import config

class AppointmentService {
  final AuthService _authService = AuthService();

  Future<List<Appointment>> fetchAppointments() async {
    final patientId = await _authService.getPatientId();
    if (patientId == null) {
      throw Exception('Patient non connecté. Veuillez vous reconnecter.');
    }

    final response = await http.get(
      Uri.parse('$API_BASE_URL/api/patient/appointments'), // Corrected endpoint
      headers: {
        'Content-Type': 'application/json',
        'X-Patient-ID': patientId,
      },
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      if (responseData['success'] == true) {
        final List<dynamic> appointmentsJson = responseData['appointments'];
        return appointmentsJson
            .map((json) => Appointment.fromJson(json))
            .toList();
      } else {
        throw Exception(responseData['message'] ?? 'Échec du chargement des rendez-vous');
      }
    } else if (response.statusCode == 401) {
      await _authService.logout(); // Logout if unauthorized
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }
    else {
      throw Exception('Échec du chargement des rendez-vous depuis le serveur (Code: ${response.statusCode})');
    }
  }

  // --- NEW SERVICE METHODS ---

  Future<List<Prescription>> fetchPrescriptions() async {
    final patientId = await _authService.getPatientId();
    if (patientId == null) {
      throw Exception('Patient non connecté.');
    }

    final response = await http.get(
      Uri.parse('$API_BASE_URL/api/patient/prescriptions'),
      headers: {
        'Content-Type': 'application/json',
        'X-Patient-ID': patientId,
      },
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      if (responseData['success'] == true) {
        final List<dynamic> dataJson = responseData['prescriptions'];
        return dataJson.map((json) => Prescription.fromJson(json)).toList();
      } else {
        throw Exception(responseData['message'] ?? 'Échec du chargement des ordonnances');
      }
    } else if (response.statusCode == 401) {
      await _authService.logout();
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }
    else {
      throw Exception('Échec du chargement des ordonnances (Code: ${response.statusCode})');
    }
  }

  Future<DietPlan?> fetchDietPlan() async {
    final patientId = await _authService.getPatientId();
    if (patientId == null) {
      throw Exception('Patient non connecté.');
    }

    final response = await http.get(
      Uri.parse('$API_BASE_URL/api/patient/diet-plan'),
      headers: {
        'Content-Type': 'application/json',
        'X-Patient-ID': patientId,
      },
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      if (responseData['success'] == true) {
        if (responseData['dietPlan'] != null) {
          return DietPlan.fromJson(responseData['dietPlan']);
        }
        return null; // No diet plan
      } else {
        throw Exception(responseData['message'] ?? 'Échec du chargement du régime');
      }
    } else if (response.statusCode == 401) {
      await _authService.logout();
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }
    else {
      throw Exception('Échec du chargement du régime (Code: ${response.statusCode})');
    }
  }

  Future<List<PaymentTransaction>> fetchPaymentHistory() async {
    final patientId = await _authService.getPatientId();
    if (patientId == null) {
      throw Exception('Patient non connecté.');
    }

    final response = await http.get(
      Uri.parse('$API_BASE_URL/api/patient/payment-history'),
      headers: {
        'Content-Type': 'application/json',
        'X-Patient-ID': patientId,
      },
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);
      if (responseData['success'] == true) {
        final List<dynamic> dataJson = responseData['paymentHistory'];
        return dataJson.map((json) => PaymentTransaction.fromJson(json)).toList();
      } else {
        throw Exception(responseData['message'] ?? 'Échec du chargement de l\'historique');
      }
    } else if (response.statusCode == 401) {
      await _authService.logout();
      throw Exception('Session expirée. Veuillez vous reconnecter.');
    }
    else {
      throw Exception('Échec du chargement de l\'historique (Code: ${response.statusCode})');
    }
  }
}