import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../models/doctor_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorProvider extends ChangeNotifier {
  List<DoctorProfile> _doctors = [];
  List<DoctorProfile> _filtered = [];
  List<DoctorProfile> _adminDoctors = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedSpecialty = 'All';
  String _selectedCity = 'All Cities';
  bool _availableOnly = false;
  RealtimeChannel? _channel;

  List<DoctorProfile> get doctors => _doctors;
  List<DoctorProfile> get filtered => _filtered;
  List<DoctorProfile> get adminDoctors => _adminDoctors;
  bool get isLoading => _isLoading;
  String get selectedSpecialty => _selectedSpecialty;
  String get selectedCity => _selectedCity;
  bool get availableOnly => _availableOnly;

  Future<void> loadDoctors() async {
    _isLoading = true;
    notifyListeners();
    try {
      _doctors = await DB.getDoctors();
      _applyFilters();
    } catch (e) {
      debugPrint('loadDoctors: $e');
    }
    _isLoading = false;
    notifyListeners();
    _subscribeRealtime();
  }

  Future<void> loadAdminDoctors() async {
    try {
      _adminDoctors = await DB.getAllDoctorsAdmin();
      notifyListeners();
    } catch (e) {
      debugPrint('loadAdminDoctors: $e');
    }
  }

  void _subscribeRealtime() {
    _channel?.unsubscribe();
    _channel = DB.doctorsChannel(() async {
      try {
        _doctors = await DB.getDoctors();
        _applyFilters();
        notifyListeners();
      } catch (_) {}
    })
      ..subscribe();
  }

  void search(String q) {
    _searchQuery = q;
    _applyFilters();
    notifyListeners();
  }

  void filterSpecialty(String s) {
    _selectedSpecialty = s;
    _applyFilters();
    notifyListeners();
  }

  void filterCity(String c) {
    _selectedCity = c;
    _applyFilters();
    notifyListeners();
  }

  void toggleAvailableOnly(bool v) {
    _availableOnly = v;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filtered = _doctors.where((d) {
      final q = _searchQuery.toLowerCase();
      final mQ = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q) ||
          d.city.toLowerCase().contains(q) ||
          d.hospital.toLowerCase().contains(q) ||
          d.clinicName.toLowerCase().contains(q);
      final mS =
          _selectedSpecialty == 'All' || d.specialty == _selectedSpecialty;
      final mC = _selectedCity == 'All Cities' || d.city == _selectedCity;
      final mA = !_availableOnly || d.available;
      return mQ && mS && mC && mA;
    }).toList();
  }

  DoctorProfile? getDoctorById(String id) {
    try {
      return _doctors.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  DoctorProfile? getDoctorByUserId(String uid) {
    try {
      return _doctors.firstWhere((d) => d.userId == uid);
    } catch (_) {
      return null;
    }
  }

  Future<DoctorProfile?> fetchDoctorByUserId(String uid) async {
    DoctorProfile? cached;
    try {
      cached = _doctors.firstWhere((d) => d.userId == uid);
    } catch (_) {}
    if (cached != null) return cached;
    try {
      return await DB.getDoctorByUserId(uid);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveDoctorProfile(
      String userId, Map<String, dynamic> data) async {
    await DB.saveDoctorProfile(userId, data);
    try {
      _doctors = await DB.getDoctors();
      _applyFilters();
      notifyListeners();
    } catch (e) {
      debugPrint('reload doctors after save: $e');
    }
  }

  Future<void> setVerified(String doctorId, bool v) async {
    await DB.setDoctorVerified(doctorId, v);
    _updateLocal(doctorId, (d) => d.isVerified = v);
  }

  Future<void> setBlocked(String doctorId, bool v) async {
    await DB.setDoctorBlocked(doctorId, v);
    if (v) {
      _doctors.removeWhere((d) => d.id == doctorId);
      _applyFilters();
    } else {
      _updateLocal(doctorId, (d) => d.isBlocked = false);
    }
    notifyListeners();
    await loadAdminDoctors();
  }

  void _updateLocal(String id, void Function(DoctorProfile) fn) {
    final i = _doctors.indexWhere((d) => d.id == id);
    if (i != -1) {
      fn(_doctors[i]);
      _applyFilters();
      notifyListeners();
    }
    final j = _adminDoctors.indexWhere((d) => d.id == id);
    if (j != -1) {
      fn(_adminDoctors[j]);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }
}
