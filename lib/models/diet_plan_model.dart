import 'package:intl/intl.dart';

class DietPlan {
  final int id;
  final String planDetails;
  final DateTime creationDate;
  final DateTime? startDate;
  final DateTime? endDate;
  final String doctorName;
  final String doctorSpecialty;

  DietPlan({
    required this.id,
    required this.planDetails,
    required this.creationDate,
    this.startDate,
    this.endDate,
    required this.doctorName,
    required this.doctorSpecialty,
  });

  factory DietPlan.fromJson(Map<String, dynamic> json) {
    return DietPlan(
      id: json['id'],
      planDetails: json['planDetails'] ?? 'N/A',
      creationDate: DateTime.parse(json['creationDate']),
      startDate:
          json['startDate'] != null ? DateTime.parse(json['startDate']) : null,
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      doctorName: json['doctorName'] ?? 'N/A',
      doctorSpecialty: json['doctorSpecialty'] ?? 'N/A',
    );
  }
  String get formattedCreationDate =>
      DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(creationDate);
  String get formattedStartDate => startDate != null
      ? DateFormat('dd/MM/yyyy', 'fr_FR').format(startDate!)
      : 'N/A';
  String get formattedEndDate => endDate != null
      ? DateFormat('dd/MM/yyyy', 'fr_FR').format(endDate!)
      : 'N/A';
}
