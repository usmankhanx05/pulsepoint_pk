import 'package:supabase_flutter/supabase_flutter.dart';

enum UserRole { patient, doctor, admin }

class AppUser {
  final String id;
  String name, email, phone, city;
  final UserRole role;
  String? avatarUrl;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.avatarUrl,
    required this.city,
    required this.createdAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
        id: m['id'] ?? '',
        name: m['name'] ?? '',
        email: m['email'] ?? '',
        phone: m['phone'] ?? '',
        city: m['city'] ?? '',
        role: UserRole.values.firstWhere(
          (r) => r.name == (m['role'] ?? 'patient'),
          orElse: () => UserRole.patient,
        ),
        avatarUrl: m['avatar_url'],
        createdAt: DateTime.tryParse(m['created_at'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toUpdateMap() => {
        'name': name,
        'phone': phone,
        'city': city,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      };
}
