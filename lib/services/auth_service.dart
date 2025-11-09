import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart'; // Import config

class AuthService {
  static const String _patientIdKey = 'patientId';
  static const String _userNameKey = 'userName';

  // Updated to match your app.js routes
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$API_BASE_URL/api/patient/login'), // Corrected endpoint
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'email': email,
          'password': password,
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        // Ensure patientId is treated as a String if it comes as int from backend
        await _saveAuthData(
            responseData['patientId'].toString(), responseData['userName']);
        return {'success': true, 'message': responseData['message']};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Erreur de connexion inconnue'
        };
      }
    } catch (e) {
      print("Login Error: $e");
      return {'success': false, 'message': 'Erreur réseau ou serveur: $e'};
    }
  }

  Future<Map<String, dynamic>> signup({
    required String nom,
    required String prenom,
    required String email,
    required String motdepass,
    required String dateNaissance, // Format YYYY-MM-DD
    required String nomMaladie,
    required String numeroTelephone,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$API_BASE_URL/api/patient/signup'), // Corrected endpoint
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'nom': nom,
          'prenom': prenom,
          'email': email,
          'motdepass': motdepass,
          'date_naissance': dateNaissance,
          'nom_maladie': nomMaladie,
          'numero_telephone': numeroTelephone,
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 201 && responseData['success'] == true) {
        return {'success': true, 'message': responseData['message']};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? "Erreur d'inscription inconnue"
        };
      }
    } catch (e) {
      print("Signup Error: $e");
      return {'success': false, 'message': 'Erreur réseau ou serveur: $e'};
    }
  }

  Future<void> _saveAuthData(String patientId, String? userName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_patientIdKey, patientId); // Store as String
    if (userName != null) {
      await prefs.setString(_userNameKey, userName);
    } else {
      await prefs.remove(_userNameKey);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_patientIdKey);
    await prefs.remove(_userNameKey);
  }

  Future<String?> getPatientId() async {
    // Returns String now
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_patientIdKey);
  }

  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  Future<bool> isLoggedIn() async {
    final patientId = await getPatientId();
    return patientId != null;
  }
}
