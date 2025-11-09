import 'package:flutter/material.dart'; // For TimeOfDay

class Intake {
  TimeOfDay time;
  double dose;

  Intake({required this.time, required this.dose});

  Map<String, dynamic> toJson() => {
    'time': '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
    'dose': dose,
  };

  factory Intake.fromJson(Map<String, dynamic> json) {
    final timeParts = (json['time'] as String? ?? "00:00").split(':');
    return Intake(
      time: TimeOfDay(hour: int.parse(timeParts[0]), minute: int.parse(timeParts[1])),
      dose: (json['dose'] as num? ?? 0).toDouble(),
    );
  }
}

class Medication {
  late final int? id;
  // final int patientId; // patientId will be sent in headers, not typically part of model for display
  String medicationName;
  String unit;
  String frequencyType;
  int? timesPerDay;
  List<Intake> intakeInstructions;
  bool isReminderEnabled;
  int? currentInventory;
  int? refillThreshold;
  DateTime? startDate;
  DateTime? endDate;
  bool isActive;
  DateTime? createdAt;
  DateTime? updatedAt;

  Medication({
    this.id,
    // required this.patientId,
    required this.medicationName,
    required this.unit,
    required this.frequencyType,
    this.timesPerDay,
    required this.intakeInstructions,
    this.isReminderEnabled = true,
    this.currentInventory,
    this.refillThreshold,
    this.startDate,
    this.endDate,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      id: json['id'] as int?,
      // patientId: json['patient_id'] as int,
      medicationName: json['medication_name'] as String,
      unit: json['unit'] as String,
      frequencyType: json['frequency_type'] as String,
      timesPerDay: json['times_per_day'] as int?,
      intakeInstructions: (json['intake_instructions'] as List<dynamic>? ?? [])
          .map((e) => Intake.fromJson(e as Map<String, dynamic>))
          .toList(),
      isReminderEnabled: json['is_reminder_enabled'] == null ? true : (json['is_reminder_enabled'] is bool ? json['is_reminder_enabled'] : json['is_reminder_enabled'].toString().toLowerCase() == 'true' || json['is_reminder_enabled'] == 1) ,
      currentInventory: json['current_inventory'] as int?,
      refillThreshold: json['refill_threshold'] as int?,
      startDate: json['start_date'] != null ? DateTime.tryParse(json['start_date']) : null,
      endDate: json['end_date'] != null ? DateTime.tryParse(json['end_date']) : null,
      isActive: json['is_active'] == null ? true : (json['is_active'] is bool ? json['is_active'] : json['is_active'] == 1),
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id, // Will be null for new medications
      // 'patient_id': patientId, // Sent in header
      'medication_name': medicationName,
      'unit': unit,
      'frequency_type': frequencyType,
      'times_per_day': timesPerDay,
      // Backend expects intake_instructions as a JSON string when posting/putting
      'intake_instructions': intakeInstructions.map((e) => e.toJson()).toList(),
      'is_reminder_enabled': isReminderEnabled,
      'current_inventory': currentInventory,
      'refill_threshold': refillThreshold,
      'start_date': startDate?.toIso8601String().split('T')[0],
      'end_date': endDate?.toIso8601String().split('T')[0],
      // 'is_active': isActive, // usually managed by delete endpoint
    };
  }

  double get totalDailyDose {
    if (frequencyType == 'on_demand' || intakeInstructions.isEmpty) {
      return 0;
    }
    return intakeInstructions.fold(0.0, (sum, intake) => sum + intake.dose);
  }

  String get daysLeftEstimation {
    if (currentInventory == null || currentInventory! <= 0 || totalDailyDose <= 0) {
      return "N/A";
    }
    final days = (currentInventory! / totalDailyDose).floor();
    return "$days jour(s)";
  }

  String get scheduleSummary {
    if (frequencyType == 'on_demand') return "À la demande";
    if (intakeInstructions.isEmpty) return "Pas d'horaire défini";
    
    String summary = "${intakeInstructions.length} fois par jour";
    if (intakeInstructions.length <= 3) {
        summary += " - " + intakeInstructions.map((e) => 
            '${e.time.hour.toString().padLeft(2, '0')}:${e.time.minute.toString().padLeft(2, '0')}'
        ).join(', ');
    }
    return summary;
  }
}

class MedicationLog {
  final int? id;
  final int medicationId;
  // final int patientId; // Sent in header
  final DateTime takenAt;
  final String? scheduledIntakeTime;
  final double doseTaken;
  final String doseUnit;
  final String status;
  final String? notes;
  final DateTime? createdAt;

  MedicationLog({
    this.id,
    required this.medicationId,
    // required this.patientId,
    required this.takenAt,
    this.scheduledIntakeTime,
    required this.doseTaken,
    required this.doseUnit,
    required this.status,
    this.notes,
    this.createdAt,
  });

   factory MedicationLog.fromJson(Map<String, dynamic> json) {
    return MedicationLog(
      id: json['id'] as int?,
      medicationId: json['medication_id'] as int,
      // patientId: json['patient_id'] as int,
      takenAt: DateTime.parse(json['taken_at'] as String),
      scheduledIntakeTime: json['scheduled_intake_time'] as String?,
      doseTaken: (json['dose_taken'] as num).toDouble(),
      doseUnit: json['dose_unit'] as String,
      status: json['status'] as String,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      // 'medication_id': medicationId, // This is part of the URL
      // 'patient_id': patientId, // Sent in header
      'taken_at_iso': takenAt.toIso8601String(),
      'scheduled_intake_time': scheduledIntakeTime,
      'dose_taken': doseTaken,
      'dose_unit': doseUnit,
      'status': status,
      'notes': notes,
    };
  }
}

class ScheduledIntakeItem {
  final int medicationId;
  final String medicationName;
  final String unit;
  final String scheduledTime; // "HH:mm"
  final double dose;
  final int? currentInventory;
  final int? refillThreshold;
  MedicationLog? log; // To store the actual log if taken/skipped for this scheduled time

  ScheduledIntakeItem({
    required this.medicationId,
    required this.medicationName,
    required this.unit,
    required this.scheduledTime,
    required this.dose,
    this.currentInventory,
    this.refillThreshold,
    this.log,
  });

  factory ScheduledIntakeItem.fromJson(Map<String, dynamic> json) {
    return ScheduledIntakeItem(
      medicationId: json['medicationId'] as int,
      medicationName: json['medicationName'] as String,
      unit: json['unit'] as String,
      scheduledTime: json['scheduledTime'] as String,
      dose: (json['dose'] as num).toDouble(),
      currentInventory: json['currentInventory'] as int?,
      refillThreshold: json['refillThreshold'] as int?,
    );
  }

  TimeOfDay get timeOfDay {
    final parts = scheduledTime.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }
}