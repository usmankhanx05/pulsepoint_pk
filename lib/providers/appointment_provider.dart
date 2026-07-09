import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/appointment_models.dart';
import '../models/doctor_models.dart';
import '../models/user_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppointmentProvider extends ChangeNotifier {
  List<Appointment> _appointments = [];
  bool _isLoading = false;
  RealtimeChannel? _channel;
  String? _filterId, _filterCol;
  String? _currentDoctorId;


  String? get currentDoctorId => _currentDoctorId;
  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;

  List<Appointment> get upcoming => _appointments
      .where((a) =>
          (a.status == AppointmentStatus.confirmed ||
              a.status == AppointmentStatus.pending) &&
          a.date.isAfter(DateTime.now()))
      .toList();
  List<Appointment> get past => _appointments
      .where((a) =>
          a.status == AppointmentStatus.completed ||
          a.status == AppointmentStatus.cancelled)
      .toList();
  List<Appointment> get pending => _appointments
      .where((a) => a.status == AppointmentStatus.pending)
      .toList();
  int get totalCompleted => _appointments
      .where((a) => a.status == AppointmentStatus.completed)
      .length;
  int get totalEarnings => _appointments
      .where((a) => a.status == AppointmentStatus.completed)
      .fold(0, (s, a) => s + a.fee);

  List<Appointment> get todayAppts {
    final now = DateTime.now();
    return _appointments
        .where((a) =>
            a.date.day == now.day &&
            a.date.month == now.month &&
            a.date.year == now.year)
        .toList();
  }

  List<Appointment> get thisWeekAppts {
    final now = DateTime.now();
    return _appointments
        .where((a) =>
            a.date.isAfter(now) &&
            a.date.isBefore(now.add(const Duration(days: 7))))
        .toList();
  }

  Future<void> loadPatientAppointments(String patientId) async {
    _isLoading = true;
    _filterId = patientId;
    _filterCol = 'patient_id';
    notifyListeners();
    try {
      _appointments = await DB.getPatientAppointments(patientId);
    } catch (e) {
      debugPrint('loadPatient: $e');
    }
    _isLoading = false;
    notifyListeners();
    _subscribe();
  }

  Future<void> loadDoctorAppointments(String doctorId) async {
    if (doctorId.trim().isEmpty) {
      debugPrint('loadDoctorAppointments: empty id — skip');
      _isLoading = false;
      notifyListeners();
      return;
    }
    // Lock this provider to this doctor — never show other doctor's data
    _currentDoctorId = doctorId;
    _filterId = doctorId;
    _filterCol = 'doctor_id';
    _isLoading = true;
    notifyListeners();
    try {
      final all = await DB.getDoctorAppointments(doctorId);
      // Triple safety: filter strictly to this doctor only
      _appointments = all.where((a) => a.doctorId == _currentDoctorId).toList();
      debugPrint(
          'loadDoctorAppointments: doctor=$doctorId → ${_appointments.length} appts');
    } catch (e) {
      debugPrint('loadDoctorAppointments error: $e');
    }
    _isLoading = false;
    notifyListeners();
    _subscribe();
  }

  Future<void> loadAllAppointments() async {
    // Safety: if this provider is locked to a doctor, refuse to load all
    if (_currentDoctorId != null) {
      debugPrint(
          'loadAllAppointments: BLOCKED — provider is locked to doctor $_currentDoctorId');
      await loadDoctorAppointments(_currentDoctorId!);
      return;
    }
    _isLoading = true;
    notifyListeners();
    try {
      _appointments = await DB.getAllAppointments();
    } catch (e) {
      debugPrint('loadAll: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  void _subscribe() {
    if (_filterId == null || _filterCol == null) return;
    _channel?.unsubscribe();
    final filterId = _filterId!;
    final filterCol = _filterCol!;
    // Use _currentDoctorId for extra safety when in doctor mode
    final lockId = _currentDoctorId ?? filterId;
    _channel = DB.appointmentsChannel(
      filterCol,
      filterId,
      (row) {
        final a = Appointment.fromMap(row);
        // Guard: ONLY accept rows for this exact doctor/patient
        final belongs = filterCol == 'doctor_id'
            ? a.doctorId == lockId
            : a.patientId == filterId;
        if (belongs && !_appointments.any((x) => x.id == a.id)) {
          _appointments.insert(0, a);
          notifyListeners();
        }
      },
      (row) {
        final idx = _appointments.indexWhere((a) => a.id == row['id']);
        if (idx != -1) {
          final updated = Appointment.fromMap(row);
          final belongs = filterCol == 'doctor_id'
              ? updated.doctorId == lockId
              : updated.patientId == filterId;
          if (belongs) {
            _appointments[idx] = updated;
            notifyListeners();
          }
        }
      },
    )..subscribe();
  }

  Future<bool> bookAppointment({
    required AppUser patient,
    required DoctorProfile doctor,
    required DateTime date,
    required String timeSlot,
    String? notes,
  }) async {
    try {

      debugPrint(
          'Booking: patient=${patient.id} doctor.id=${doctor.id} doctor.userId=${doctor.userId}');
      final data = {
        'patient_id': patient.id, 'patient_name': patient.name,
        'doctor_id': doctor.id,
        'doctor_name': doctor.name,
        'specialty': doctor.specialty,
        'date': date.toIso8601String(),
        'time_slot': timeSlot, 'status': 'pending',
        'notes': notes ?? '', 'fee': doctor.fee,
      };
      final newId = await DB.bookAppointment(data);
      final newAppt = Appointment(
        id: newId,
        patientId: patient.id,
        patientName: patient.name,
        doctorId: doctor.id,
        doctorName: doctor.name,
        specialty: doctor.specialty,
        date: date,
        timeSlot: timeSlot,
        status: AppointmentStatus.pending,
        notes: notes,
        fee: doctor.fee,
        createdAt: DateTime.now(),
      );
      // Only add to local list if this is the patient booking (not doctor's provider)
      if (_currentDoctorId == null &&
          !_appointments.any((a) => a.id == newId)) {
        _appointments.insert(0, newAppt);
        notifyListeners();
      }
      // Notify doctor
      if (doctor.userId.isNotEmpty) {
        await DB.createNotification(
            doctor.userId,
            'New Appointment Request 📅',
            '${patient.name} booked for ${date.day}/${date.month} at $timeSlot',
            'new_appointment');
      }
      return true;
    } catch (e) {
      debugPrint('bookAppointment: $e');
      return false;
    }
  }

  Future<void> updateStatus(String id, AppointmentStatus status) async {
    final idx = _appointments.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final old = _appointments[idx];
    _appointments[idx] = old.copyWith(status: status);
    notifyListeners();
    try {
      await DB.updateAppointmentStatus(id, status.name);
      // Notify patient
      if (old.patientId.isNotEmpty) {
        await DB.createNotification(
            old.patientId,
            _statusTitle(status),
            _statusBody(status, old.doctorName, old.date, old.timeSlot),
            status.name);
      }
    } catch (e) {
      _appointments[idx] = old; // revert
      notifyListeners();
      debugPrint('updateStatus: $e');
    }
  }

  String _statusTitle(AppointmentStatus s) {
    switch (s) {
      case AppointmentStatus.confirmed:
        return 'Appointment Confirmed ✅';
      case AppointmentStatus.cancelled:
        return 'Appointment Cancelled ❌';
      case AppointmentStatus.completed:
        return 'Visit Completed 🎉';
      default:
        return 'Appointment Update';
    }
  }

  String _statusBody(
          AppointmentStatus s, String doc, DateTime d, String slot) =>
      'Your appointment with $doc on ${d.day}/${d.month} at $slot has been ${s.name}.';

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }
}
