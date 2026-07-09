import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_models.dart';
import '../models/doctor_models.dart';
import '../models/appointment_models.dart';
import '../models/notification_models.dart';
import '../constants/app_data.dart';

const String _supabaseUrl = 'https://eyfkdqbugnizsxicalqr.supabase.co';
const String _supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImV5ZmtkcWJ1Z25penN4aWNhbHFyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg3NjY1NTEsImV4cCI6MjA5NDM0MjU1MX0.MPja5D8tEIYaMo_UvcsgtGygj9soAF937nI8IMNYqos';

class DB {
  static SupabaseClient get _c => Supabase.instance.client;

  static Future<void> init() async {
    await Supabase.initialize(url: _supabaseUrl, anonKey: _supabaseAnonKey);
  }

  static User? get currentAuthUser => _c.auth.currentUser;

  //  AUTH
  static Future<AuthResponse> signUp(String email, String password, String name,
      String phone, UserRole role) async {
    final res = await _c.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'name': name.trim(), 'role': role.name},
    );
    if (res.user != null) {
      await Future.delayed(const Duration(milliseconds: 800));
      try {
        await _c.from('profiles').upsert({
          'id': res.user!.id,
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'role': role.name,
          'city': '',
          'avatar_url': '',
        }, onConflict: 'id');
      } catch (e) {
        debugPrint('Profile upsert: $e');
      }

      if (role == UserRole.doctor) {
        try {
          await _c.from('doctors').upsert({
            'user_id': res.user!.id,
            'name': name.trim(),
            'specialty': '',
            'phone': phone.trim(),
            'available': true,
            'available_days': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
            'time_slots': [
              '09:00 AM',
              '10:00 AM',
              '11:00 AM',
              '02:00 PM',
              '03:00 PM',
              '04:00 PM'
            ],
            'is_verified': false,
            'is_blocked': false,
            'rating': 0.0,
            'review_count': 0,
            'experience': 0,
            'fee': 0,
          }, onConflict: 'user_id');
        } catch (e) {
          debugPrint('Doctor record upsert: $e');
        }
      }
    }
    return res;
  }

  static Future<AuthResponse> signIn(String email, String password) async =>
      _c.auth.signInWithPassword(email: email.trim(), password: password);

  static Future<void> signOut() => _c.auth.signOut();
  static Future<void> resetPassword(String email) =>
      _c.auth.resetPasswordForEmail(email.trim());

  //  PROFILES
  static Future<Map<String, dynamic>?> getProfile(String userId) async {
    try {
      return await _c.from('profiles').select().eq('id', userId).maybeSingle();
    } catch (e) {
      debugPrint('getProfile error: $e');
      return null;
    }
  }

  static Future<void> updateProfile(
      String userId, Map<String, dynamic> data) async {
    await _c.from('profiles').upsert(
      {'id': userId, ...data, 'updated_at': DateTime.now().toIso8601String()},
      onConflict: 'id',
    );
  }

  //  AVATAR UPLOAD
  static Future<String?> uploadAvatar(String userId, File file) async {
    try {
      String ext = file.path.split('.').last.toLowerCase();
      if (ext == 'jpg') ext = 'jpeg';
      if (!['jpeg', 'png', 'gif', 'webp'].contains(ext)) ext = 'jpeg';
      final path = 'avatar_$userId.$ext';
      final bytes = await file.readAsBytes();
      final mimeType = 'image/$ext';
      try {
        await _c.storage.from('avatars').uploadBinary(
              path,
              bytes,
              fileOptions: FileOptions(contentType: mimeType, upsert: true),
            );
      } catch (_) {
        try {
          await _c.storage.from('avatars').updateBinary(
                path,
                bytes,
                fileOptions: FileOptions(contentType: mimeType),
              );
        } catch (e) {
          debugPrint('updateBinary error: $e');
          return null;
        }
      }
      final url = _c.storage.from('avatars').getPublicUrl(path);
      return '$url?v=${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      debugPrint('uploadAvatar error: $e');
      return null;
    }
  }

  //  DOCTORS
  static Future<List<DoctorProfile>> getDoctors() async {
    final data = await _c
        .from('doctors')
        .select()
        .eq('is_blocked', false)
        .order('rating', ascending: false);
    return (data as List).map((r) => DoctorProfile.fromMap(r)).toList();
  }

  static Future<List<DoctorProfile>> getAllDoctorsAdmin() async {
    final data =
        await _c.from('doctors').select().order('created_at', ascending: false);
    return (data as List).map((r) => DoctorProfile.fromMap(r)).toList();
  }

  static Future<DoctorProfile?> getDoctorByUserId(String userId) async {
    final data =
        await _c.from('doctors').select().eq('user_id', userId).maybeSingle();
    return data != null ? DoctorProfile.fromMap(data) : null;
  }

  static Future<List<DoctorReview>> getReviews(String doctorId) async {
    final data = await _c
        .from('reviews')
        .select()
        .eq('doctor_id', doctorId)
        .order('created_at', ascending: false)
        .limit(50);
    return (data as List).map((r) => DoctorReview.fromMap(r)).toList();
  }

  static Future<void> saveDoctorProfile(
      String userId, Map<String, dynamic> data) async {
    final payload = Map<String, dynamic>.from(data)
      ..['user_id'] = userId
      ..['updated_at'] = DateTime.now().toIso8601String();
    payload.removeWhere((k, v) => v == null);
    final existing = await _c
        .from('doctors')
        .select('id,user_id')
        .eq('user_id', userId)
        .maybeSingle();
    if (existing != null) {
      await _c.from('doctors').update(payload).eq('user_id', userId);
    } else {
      payload.putIfAbsent('is_blocked', () => false);
      payload.putIfAbsent('is_verified', () => false);
      payload.putIfAbsent('rating', () => 0.0);
      payload.putIfAbsent('review_count', () => 0);
      payload.putIfAbsent('experience', () => 0);
      payload.putIfAbsent('fee', () => 0);
      payload.putIfAbsent('available', () => true);
      payload.putIfAbsent('available_days', () => <String>[]);
      payload.putIfAbsent(
          'time_slots', () => AppData.defaultSlots.take(6).toList());
      await _c.from('doctors').insert(payload);
    }
  }

  static Future<void> setDoctorVerified(String doctorId, bool v) async =>
      _c.from('doctors').update({'is_verified': v}).eq('id', doctorId);

  static Future<void> setDoctorBlocked(String doctorId, bool v) async =>
      _c.from('doctors').update({'is_blocked': v}).eq('id', doctorId);

  static Future<void> submitReview(String doctorId, String? patientId,
      String patientName, double rating, String comment) async {
    await _c.from('reviews').insert({
      'doctor_id': doctorId,
      'patient_id': patientId,
      'patient_name': patientName,
      'rating': rating,
      'comment': comment,
    });
  }

  //  APPOINTMENTS
  static Future<List<Appointment>> getPatientAppointments(
      String patientId) async {
    final data = await _c
        .from('appointments')
        .select()
        .eq('patient_id', patientId)
        .order('date', ascending: false);
    return (data as List).map((r) => Appointment.fromMap(r)).toList();
  }

  static Future<List<Appointment>> getDoctorAppointments(
      String doctorId) async {
    if (doctorId.isEmpty) return [];
    final data = await _c
        .from('appointments')
        .select()
        .eq('doctor_id', doctorId)
        .order('date', ascending: false);
    return (data as List).map((r) => Appointment.fromMap(r)).toList();
  }

  static Future<List<Appointment>> getAllAppointments() async {
    final data = await _c
        .from('appointments')
        .select()
        .order('created_at', ascending: false);
    return (data as List).map((r) => Appointment.fromMap(r)).toList();
  }

  static Future<String> bookAppointment(Map<String, dynamic> data) async {
    final res =
        await _c.from('appointments').insert(data).select('id').single();
    return res['id'] as String;
  }

  static Future<void> updateAppointmentStatus(String id, String status) async {
    await _c.from('appointments').update({
      'status': status,
      'updated_at': DateTime.now().toIso8601String()
    }).eq('id', id);
  }

  //  NOTIFICATIONS
  static Future<List<AppNotification>> getNotifications(String userId) async {
    try {
      final data = await _c
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(30);
      return (data as List).map((r) => AppNotification.fromMap(r)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> markNotificationRead(String id) async {
    try {
      await _c.from('notifications').update({'is_read': true}).eq('id', id);
    } catch (_) {}
  }

  static Future<void> createNotification(
      String userId, String title, String body, String type) async {
    try {
      await _c.from('notifications').insert({
        'user_id': userId,
        'title': title,
        'body': body,
        'type': type,
        'is_read': false,
      });
    } catch (e) {
      debugPrint('createNotif error: $e');
    }
  }

  //  ADMIN STATS
  static Future<int> getTotalUsers() async {
    try {
      final res = await _c.from('profiles').select('id');
      return (res as List).length;
    } catch (_) {
      return 0;
    }
  }

  // REALTIME
  static RealtimeChannel appointmentsChannel(
      String filterCol,
      String filterVal,
      void Function(Map<String, dynamic>) onInsert,
      void Function(Map<String, dynamic>) onUpdate) {
    return _c
        .channel('appts:$filterVal:${DateTime.now().millisecondsSinceEpoch}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'appointments',
          filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: filterCol,
              value: filterVal),
          callback: (p) {
            if (p.newRecord.isNotEmpty) onInsert(p.newRecord);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'appointments',
          filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: filterCol,
              value: filterVal),
          callback: (p) {
            if (p.newRecord.isNotEmpty) onUpdate(p.newRecord);
          },
        );
  }

  static RealtimeChannel doctorsChannel(void Function() onChange) {
    return _c
        .channel('doctors:${DateTime.now().millisecondsSinceEpoch}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'doctors',
          callback: (_) => onChange(),
        );
  }

  static RealtimeChannel notificationsChannel(
      String userId, void Function(Map<String, dynamic>) onInsert) {
    return _c.channel('notifs:$userId').onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: userId),
          callback: (p) {
            if (p.newRecord.isNotEmpty) onInsert(p.newRecord);
          },
        );
  }
}
