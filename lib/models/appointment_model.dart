import 'package:intl/intl.dart';
import 'package:medicavie_patient_app/services/notification_service.dart';

class Appointment {
  final int id;
  final DateTime dateTime;
  final String status;
  final String? notes;
  final String? refusalReason;
  final String? paymentStatus;
  final String doctorName;
  final String doctorSpecialty;

  Appointment({
    required this.id,
    required this.dateTime,
    required this.status,
    this.notes,
    this.refusalReason,
    this.paymentStatus,
    required this.doctorName,
    required this.doctorSpecialty,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] as int,
      dateTime: DateTime.parse(json['dateTime'] as String),
      status: json['status'] as String? ?? 'Inconnu',
      notes: json['notes'] as String?,
      refusalReason: json['refusalReason'] as String?,
      paymentStatus: json['paymentStatus'] as String?,
      doctorName: json['doctorName'] as String? ?? 'N/A',
      doctorSpecialty: json['doctorSpecialty'] as String? ?? 'N/A',
    );
  }

  String get formattedDateTime {
    final DateFormat formatter = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
    return formatter.format(dateTime);
  }

  String get translatedStatus {
    switch (status.toLowerCase()) {
      case 'confirmé':
      case 'confirmed':
        return 'Confirmé';
      case 'en_attente':
      case 'pending':
        return 'En attente';
      case 'annulé':
      case 'cancelled':
      case 'refusé':
      case 'refused':
        return 'Annulé/Refusé';
      default:
        return status;
    }
  }

  bool get isConfirmed =>
      status.toLowerCase() == 'confirmed' || status.toLowerCase() == 'confirmé';

  Future<void> scheduleNotifications() async {
    if (!isConfirmed) return;

   // final notificationService = NotificationService();
   // final notificationId = id;

    // Cancel existing notifications first
    await cancelNotifications();

    // Schedule notification 1 day before
   // await notificationService.scheduleAppointmentNotification(
    //  id: notificationId,
    //  title: 'Rappel de rendez-vous',
    //  body:
      //    'Vous avez un rendez-vous demain avec Dr. $doctorName à ${DateFormat('HH:mm', 'fr_FR').format(dateTime)}',
  //    appointmentTime: dateTime,
  //    minutesBefore: 1440, // 24h
   // );
//
    // 2 hours before
   // await notificationService.scheduleAppointmentNotification(
   //   id: notificationId + 1,
 //     title: 'Rappel de rendez-vous',
   //   body: 'Vous avez un rendez-vous dans 2 heures avec Dr. $doctorName',
  ////    appointmentTime: dateTime,
  //    minutesBefore: 120,
  //  );

    // 30 minutes before
  //  await notificationService.scheduleAppointmentNotification(
  //    id: notificationId + 2,
  //    title: 'Votre rendez-vous approche',
   //   body: 'Votre rendez-vous avec Dr. $doctorName commence dans 30 minutes',
   //   appointmentTime: dateTime,
 //     minutesBefore: 30,
 //   );
  }

  Future<void> cancelNotifications() async {
  //  final notificationService = NotificationService();
 //   await notificationService.cancelNotification(id);
 //   await notificationService.cancelNotification(id + 1);
 //   await notificationService.cancelNotification(id + 2);
  }
}
