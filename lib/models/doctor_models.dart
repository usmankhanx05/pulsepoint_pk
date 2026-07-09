class DoctorProfile {
  final String id, userId;
  String name,
      specialty,
      qualification,
      hospital,
      clinicName,
      clinicAddress,
      city;
  double lat, lng, rating;
  int reviewCount, experience, fee;
  bool available, isVerified, isBlocked;
  String about, licenseNo, phone;
  String? photoUrl;
  List<String> availableDays, timeSlots;

  DoctorProfile({
    required this.id,
    required this.userId,
    required this.name,
    required this.specialty,
    required this.qualification,
    required this.hospital,
    required this.clinicName,
    required this.clinicAddress,
    required this.city,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.reviewCount,
    required this.experience,
    required this.fee,
    required this.available,
    required this.about,
    required this.licenseNo,
    required this.phone,
    this.photoUrl,
    required this.availableDays,
    required this.timeSlots,
    required this.isVerified,
    required this.isBlocked,
  });

  factory DoctorProfile.fromMap(Map<String, dynamic> m) => DoctorProfile(
        id: m['id'] ?? '',
        userId: m['user_id'] ?? '',
        name: m['name'] ?? '',
        specialty: m['specialty'] ?? '',
        qualification: m['qualification'] ?? '',
        hospital: m['hospital'] ?? '',
        clinicName: m['clinic_name'] ?? '',
        clinicAddress: m['clinic_address'] ?? '',
        city: m['city'] ?? '',
        lat: (m['lat'] as num?)?.toDouble() ?? 30.3753,
        lng: (m['lng'] as num?)?.toDouble() ?? 69.3451,
        rating: (m['rating'] as num?)?.toDouble() ?? 0.0,
        reviewCount: (m['review_count'] as num?)?.toInt() ?? 0,
        experience: (m['experience'] as num?)?.toInt() ?? 0,
        fee: (m['fee'] as num?)?.toInt() ?? 0,
        available: m['available'] ?? true,
        about: m['about'] ?? '',
        licenseNo: m['license_no'] ?? '',
        phone: m['phone'] ?? '',
        photoUrl: m['photo_url'],
        availableDays: List<String>.from(m['available_days'] ?? []),
        timeSlots: List<String>.from(m['time_slots'] ?? []),
        isVerified: m['is_verified'] ?? false,
        isBlocked: m['is_blocked'] ?? false,
      );
}

class DoctorReview {
  final String id, patientName, comment;
  final double rating;
  final DateTime date;

  DoctorReview({
    required this.id,
    required this.patientName,
    required this.rating,
    required this.comment,
    required this.date,
  });

  factory DoctorReview.fromMap(Map<String, dynamic> m) => DoctorReview(
        id: m['id'] ?? '',
        patientName: m['patient_name'] ?? 'Patient',
        rating: (m['rating'] as num?)?.toDouble() ?? 5.0,
        comment: m['comment'] ?? '',
        date: DateTime.tryParse(m['created_at'] ?? '') ?? DateTime.now(),
      );
}
