import 'package:supabase_flutter/supabase_flutter.dart';

enum AppointmentStatus { pending, confirmed, completed, cancelled }

class Appointment {
  final String id,
      patientId,
      patientName,
      doctorId,
      doctorName,
      specialty,
      timeSlot;
  final DateTime date, createdAt;
  AppointmentStatus status;
  final String? notes;
  final int fee;

  Appointment({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.timeSlot,
    required this.status,
    this.notes,
    required this.fee,
    required this.createdAt,
  });

  factory Appointment.fromMap(Map<String, dynamic> m) => Appointment(
        id: m['id'] ?? '',
        patientId: m['patient_id'] ?? '',
        patientName: m['patient_name'] ?? '',
        doctorId: m['doctor_id'] ?? '',
        doctorName: m['doctor_name'] ?? '',
        specialty: m['specialty'] ?? '',
        date: DateTime.tryParse(m['date'] ?? '') ?? DateTime.now(),
        timeSlot: m['time_slot'] ?? '',
        status: AppointmentStatus.values.firstWhere(
          (s) => s.name == (m['status'] ?? 'pending'),
          orElse: () => AppointmentStatus.pending,
        ),
        notes: m['notes'],
        fee: (m['fee'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.tryParse(m['created_at'] ?? '') ?? DateTime.now(),
      );

  Appointment copyWith({AppointmentStatus? status}) => Appointment(
        id: id,
        patientId: patientId,
        patientName: patientName,
        doctorId: doctorId,
        doctorName: doctorName,
        specialty: specialty,
        date: date,
        timeSlot: timeSlot,
        status: status ?? this.status,
        notes: notes,
        fee: fee,
        createdAt: createdAt,
      );
}
