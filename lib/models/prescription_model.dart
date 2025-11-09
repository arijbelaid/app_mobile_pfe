import 'package:intl/intl.dart';

class Prescription {
  final int id;
  final String medications;
  final String? notes;
  final DateTime creationDate;
  final DateTime? startDate;
  final DateTime? endDate;
  final String doctorName;
  final String doctorSpecialty;

  Prescription({
    required this.id,
    required this.medications,
    this.notes,
    required this.creationDate,
    this.startDate,
    this.endDate,
    required this.doctorName,
    required this.doctorSpecialty,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      id: json['id'],
      medications: json['medications'] ?? 'N/A',
      notes: json['notes'],
      creationDate: DateTime.parse(json['creationDate']),
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      doctorName: json['doctorName'] ?? 'N/A',
      doctorSpecialty: json['doctorSpecialty'] ?? 'N/A',
    );
  }

  String get formattedCreationDate => DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(creationDate);
  String get formattedStartDate => startDate != null ? DateFormat('dd/MM/yyyy', 'fr_FR').format(startDate!) : 'N/A';
  String get formattedEndDate => endDate != null ? DateFormat('dd/MM/yyyy', 'fr_FR').format(endDate!) : 'N/A';
}