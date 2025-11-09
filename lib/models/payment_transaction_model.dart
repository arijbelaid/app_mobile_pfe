import 'package:intl/intl.dart';

class PaymentTransaction {
  final int id;
  final double amount;
  final String paymentMethod;
  final String? transactionId;
  final DateTime paymentDate;
  final String status;
  final DateTime appointmentDate;
  final String doctorName;

  PaymentTransaction({
    required this.id,
    required this.amount,
    required this.paymentMethod,
    this.transactionId,
    required this.paymentDate,
    required this.status,
    required this.appointmentDate,
    required this.doctorName,
  });

  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id'],
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] ?? 'N/A',
      transactionId: json['transactionId'],
      paymentDate: DateTime.parse(json['paymentDate']),
      status: json['status'] ?? 'N/A',
      appointmentDate: DateTime.parse(json['appointmentDate']),
      doctorName: json['doctorName'] ?? 'N/A',
    );
  }
  String get formattedPaymentDate =>
      DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(paymentDate);
  String get formattedAppointmentDate =>
      DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(appointmentDate);
}
