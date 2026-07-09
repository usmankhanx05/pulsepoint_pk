import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/doctor_provider.dart';
import '../../constants/app_colors.dart';
import '../../models/doctor_models.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import '../doctor_detail_screen.dart';

class AdminDoctorsScreen extends StatelessWidget {
  const AdminDoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dp = context.watch<DoctorProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Doctors'),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: dp.loadAdminDoctors)
        ],
      ),
      body: dp.adminDoctors.isEmpty
          ? (dp.isLoading
              ? const Center(child: CircularProgressIndicator())
              : const EmptyState(
                  Icons.medical_services_rounded,
                  'No doctors yet',
                  'Doctors appear when they sign up and complete their profile'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: dp.adminDoctors.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _ADCard(doctor: dp.adminDoctors[i]),
            ),
    );
  }
}

class _ADCard extends StatelessWidget {
  final DoctorProfile doctor;
  const _ADCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    final dp = context.read<DoctorProvider>();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)
          ]),
      child: Column(
        children: [
          Row(
            children: [
              Avatar(
                  url: doctor.photoUrl,
                  name: doctor.name,
                  size: 50,
                  color: AppColors.adminPrimary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctor.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                            fontSize: 14)),
                    Text(
                        doctor.specialty.isNotEmpty
                            ? '${doctor.specialty} · ${doctor.city.isNotEmpty ? doctor.city : 'Pakistan'}'
                            : 'Incomplete profile',
                        style: const TextStyle(
                            color: AppColors.textMid, fontSize: 12)),
                    if (doctor.fee > 0)
                      Text('PKR ${doctor.fee} · ${doctor.experience} yrs exp',
                          style: const TextStyle(
                              color: AppColors.textLight, fontSize: 11)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: doctor.isVerified
                            ? AppColors.success.withOpacity(0.1)
                            : AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(doctor.isVerified ? 'Verified' : 'Unverified',
                        style: TextStyle(
                            color: doctor.isVerified
                                ? AppColors.success
                                : AppColors.warning,
                            fontSize: 10,
                            fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                        color: doctor.isBlocked
                            ? AppColors.error.withOpacity(0.1)
                            : doctor.available
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.textLight.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text(
                        doctor.isBlocked
                            ? 'Blocked'
                            : doctor.available
                                ? 'Active'
                                : 'Inactive',
                        style: TextStyle(
                            color: doctor.isBlocked
                                ? AppColors.error
                                : doctor.available
                                    ? AppColors.success
                                    : AppColors.textLight,
                            fontSize: 10,
                            fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _AB('View', AppColors.primary, () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => DoctorDetailScreen(doctor: doctor)));
              }),
              const SizedBox(width: 8),
              _AB(doctor.isVerified ? 'Revoke' : 'Verify',
                  doctor.isVerified ? AppColors.warning : AppColors.success,
                  () async {
                await dp.setVerified(doctor.id, !doctor.isVerified);
                showSnack(
                    context,
                    doctor.isVerified
                        ? 'Verification revoked'
                        : 'Doctor verified ✓',
                    doctor.isVerified ? AppColors.warning : AppColors.success);
              }),
              const SizedBox(width: 8),
              _AB(doctor.isBlocked ? 'Unblock' : 'Block',
                  doctor.isBlocked ? AppColors.success : AppColors.error,
                  () async {
                if (doctor.isBlocked) {
                  await dp.setBlocked(doctor.id, false);
                  showSnack(context, 'Doctor unblocked', AppColors.success);
                } else {
                  showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                            title: const Text('Block Doctor?',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                            content: Text(
                                'Block ${doctor.name}? They won\'t appear in search.'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel')),
                              ElevatedButton(
                                  onPressed: () async {
                                    Navigator.pop(context);
                                    await dp.setBlocked(doctor.id, true);
                                    showSnack(context, '${doctor.name} blocked',
                                        AppColors.error);
                                  },
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.error),
                                  child: const Text('Block')),
                            ],
                          ));
                }
              }),
            ],
          ),
        ],
      ),
    );
  }
}

class _AB extends StatelessWidget {
  final String l;
  final Color c;
  final VoidCallback t;
  const _AB(this.l, this.c, this.t);

  @override
  Widget build(BuildContext context) => Expanded(
        child: GestureDetector(
          onTap: t,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: BoxDecoration(
                color: c.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: c.withOpacity(0.3))),
            child: Center(
                child: Text(l,
                    style: TextStyle(
                        color: c, fontWeight: FontWeight.w700, fontSize: 11))),
          ),
        ),
      );
}
