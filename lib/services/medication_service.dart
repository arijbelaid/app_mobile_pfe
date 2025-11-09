import 'dart:convert';
import 'package:http/http.dart' as http;

// Assuming medication.dart is in lib/models/medication.dart
// **VERIFY THIS PATH IS CORRECT FOR YOUR PROJECT STRUCTURE**

// Import your config.dart file
// **VERIFY THIS PATH IS CORRECT. If config.dart is in lib/ then it's correct.**
import 'package:medicavie_patient_app/config.dart';
import 'package:medicavie_patient_app/screens/models/medication.dart';

import 'package:shared_preferences/shared_preferences.dart';

class MedicationService {
  // Use the constant from your config.dart
  final String _baseUrl = API_BASE_URL;

  Future<String?> _getPatientId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('patientId');
  }

  Future<Map<String, String>> _getHeaders() async {
    final patientId = await _getPatientId();
    if (patientId == null) {
      throw Exception("Patient ID not found. Please login again.");
    }
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      'x-patient-id': patientId,
    };
  }

  Future<List<Medication>> getMedications() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/api/patient/medications'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        List<dynamic> medicationsJson = data['medications'];
        return medicationsJson
            .map((json) => Medication.fromJson(json))
            .toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to load medications');
      }
    } else {
      print('Error fetching medications: ${response.body}');
      throw Exception('Failed to load medications: ${response.statusCode}');
    }
  }

  Future<Medication> getMedicationById(int medicationId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/api/patient/medications/$medicationId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['medication'] != null) {
        return Medication.fromJson(data['medication']);
      } else {
        throw Exception(data['message'] ?? 'Failed to load medication details');
      }
    } else {
      throw Exception(
          'Failed to load medication details: ${response.statusCode}');
    }
  }

  Future<bool> addMedication(Medication medication) async {
    final headers = await _getHeaders();
    final body = medication.toJson();
    body['intake_instructions'] = jsonEncode(body['intake_instructions']);

    final response = await http.post(
      Uri.parse('$_baseUrl/api/patient/medications'),
      headers: headers,
      body: jsonEncode(body),
    );
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } else {
      final data = jsonDecode(response.body);
      print('Failed to add medication: ${response.body}');
      throw Exception(data['message'] ??
          'Failed to add medication: ${response.statusCode}');
    }
  }

  Future<bool> updateMedication(Medication medication) async {
    if (medication.id == null)
      throw Exception("Medication ID is required for update.");
    final headers = await _getHeaders();
    final body = medication.toJson();
    body['intake_instructions'] = jsonEncode(body['intake_instructions']);

    final response = await http.put(
      Uri.parse('$_baseUrl/api/patient/medications/${medication.id}'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } else {
      final data = jsonDecode(response.body);
      print('Failed to update medication: ${response.body}');
      throw Exception(data['message'] ??
          'Failed to update medication: ${response.statusCode}');
    }
  }

  Future<bool> deleteMedication(int medicationId) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$_baseUrl/api/patient/medications/$medicationId'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ??
          'Failed to delete medication: ${response.statusCode}');
    }
  }

  Future<bool> updateMedicationInventory(
      int medicationId, int newInventoryAmount) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$_baseUrl/api/patient/medications/$medicationId/inventory'),
      headers: headers,
      body: jsonEncode({'new_inventory_amount': newInventoryAmount}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ??
          'Failed to update inventory: ${response.statusCode}');
    }
  }

  Future<bool> logMedicationIntake(MedicationLog logEntry) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse(
          '$_baseUrl/api/patient/medications/${logEntry.medicationId}/log'),
      headers: headers,
      body: jsonEncode(logEntry.toJson()),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } else {
      final data = jsonDecode(response.body);
      print('Failed to log intake: ${response.body}');
      throw Exception(data['message'] ??
          'Failed to log medication intake: ${response.statusCode}');
    }
  }

  Future<List<MedicationLog>> getMedicationLogs(int medicationId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/api/patient/medications/$medicationId/logs'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        List<dynamic> logsJson = data['logs'];
        return logsJson.map((json) => MedicationLog.fromJson(json)).toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to load medication logs');
      }
    } else {
      throw Exception('Failed to load medication logs: ${response.statusCode}');
    }
  }

  Future<List<ScheduledIntakeItem>> getTodayScheduledIntakes() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/api/patient/medications/today-schedule'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        List<dynamic> intakesJson = data['scheduledIntakes'];
        return intakesJson
            .map((json) => ScheduledIntakeItem.fromJson(json))
            .toList();
      } else {
        throw Exception(
            data['message'] ?? 'Failed to load today\'s scheduled intakes');
      }
    } else {
      print('Error fetching today scheduled intakes: ${response.body}');
      throw Exception(
          'Failed to load today\'s scheduled intakes: ${response.statusCode}');
    }
  }
}
