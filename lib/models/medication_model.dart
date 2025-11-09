import 'package:flutter/material.dart';

class Medication {
  final String id;
  final String name;
  final String unit;
  final String frequency;
  final List<TimeOfDay> intakeTimes;
  final List<int> doses;
  final int currentInventory;
  final int? reminderThreshold;
  final bool remindersEnabled;

  Medication({
    required this.id,
    required this.name,
    required this.unit,
    required this.frequency,
    required this.intakeTimes,
    required this.doses,
    required this.currentInventory,
    this.reminderThreshold,
    required this.remindersEnabled,
  });

  String get scheduleDescription {
    final times = intakeTimes.map((time) {
      final hour = time.hourOfPeriod;
      final minute = time.minute.toString().padLeft(2, '0');
      final period = time.period == DayPeriod.am ? 'AM' : 'PM';
      return '$hour:$minute $period';
    }).join(' and ');

    return '$frequency - $times';
  }
}
