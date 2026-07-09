import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/admin_provider.dart';
import '../../constants/app_colors.dart';
import '../../models/doctor_models.dart';
import '../../models/appointment_models.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final dp = context.watch<DoctorProvider>();
    final ap = context.watch<AppointmentProvider>();
    final adm = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          dp.loadDoctors();
          dp.loadAdminDoctors();
          ap.loadAllAppointments();
          adm.loadStats();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 140,
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: AppColors.adminPrimary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.adminPrimary, Color(0xFF4F46E5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Admin Panel',
                                        style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13)),
                                    SizedBox(height: 4),
                                    Text('PulsePoint PK',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8)),
                                child: const Text('LIVE',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      children: [
                        _AK(
                            'Total Doctors',
                            '${dp.adminDoctors.length}',
                            Icons.medical_services_rounded,
                            AppColors.doctorPrimary,
                            '${dp.adminDoctors.where((d) => d.isVerified).length} verified'),
                        _AK(
                            'Total Users',
                            '${adm.totalUsers}',
                            Icons.people_rounded,
                            AppColors.primary,
                            'Registered'),
                        _AK(
                            'All Appointments',
                            '${ap.appointments.length}',
                            Icons.calendar_month_rounded,
                            AppColors.adminPrimary,
                            '${ap.pending.length} pending'),
                        _AK(
                            'Revenue',
                            'PKR ${ap.totalEarnings}',
                            Icons.payments_rounded,
                            AppColors.success,
                            'From completed'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Appointment Status',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        children: AppointmentStatus.values.map((s) {
                          final count = ap.appointments
                              .where((a) => a.status == s)
                              .length;
                          final total = ap.appointments.isNotEmpty
                              ? ap.appointments.length
                              : 1;
                          final pct = count / total;
                          final color = s == AppointmentStatus.pending
                              ? AppColors.pending
                              : s == AppointmentStatus.confirmed
                                  ? AppColors.confirmed
                                  : s == AppointmentStatus.completed
                                      ? AppColors.completed
                                      : AppColors.cancelled;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                      color: color, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width: 85,
                                  child: Text(
                                      s.name[0].toUpperCase() +
                                          s.name.substring(1),
                                      style: const TextStyle(
                                          color: AppColors.textMid,
                                          fontSize: 13)),
                                ),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                        value: pct,
                                        backgroundColor: AppColors.background,
                                        valueColor:
                                            AlwaysStoppedAnimation(color),
                                        minHeight: 8),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text('$count',
                                    style: TextStyle(
                                        color: color,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Pending Verification',
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark)),
                    const SizedBox(height: 12),
                    if (dp.isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (dp.adminDoctors
                        .where((d) => !d.isVerified && !d.isBlocked)
                        .isEmpty)
                      const EmptyState(Icons.verified_rounded,
                          'All doctors verified', 'No pending verifications')
                    else
                      ...dp.adminDoctors
                          .where((d) => !d.isVerified && !d.isBlocked)
                          .map((d) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _AVerCard(doctor: d),
                              )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AK extends StatelessWidget {
  final String l, v, sub;
  final IconData icon;
  final Color color;
  const _AK(this.l, this.v, this.icon, this.color, this.sub);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: color, size: 20),
                ),
                const Spacer(),
                Text(sub,
                    style: const TextStyle(
                        color: AppColors.textLight, fontSize: 10)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v,
                    style: TextStyle(
                        color: color,
                        fontSize: 20,
                        fontWeight: FontWeight.w800)),
                Text(l,
                    style: const TextStyle(
                        color: AppColors.textMid, fontSize: 11)),
              ],
            ),
          ],
        ),
      );
}

class _AVerCard extends StatelessWidget {
  final DoctorProfile doctor;
  const _AVerCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    final dp = context.read<DoctorProvider>();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.warning.withOpacity(0.3))),
      child: Row(
        children: [
          Avatar(
              url: doctor.photoUrl,
              name: doctor.name,
              size: 46,
              color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doctor.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark)),
                Text(
                    doctor.specialty.isNotEmpty
                        ? doctor.specialty
                        : 'No specialty set',
                    style: const TextStyle(
                        color: AppColors.textMid, fontSize: 12)),
                if (doctor.licenseNo.isNotEmpty)
                  Text('License: ${doctor.licenseNo}',
                      style: const TextStyle(
                          color: AppColors.textLight, fontSize: 11)),
              ],
            ),
          ),
          Column(
            children: [
              GestureDetector(
                onTap: () async {
                  await dp.setVerified(doctor.id, true);
                  showSnack(context, 'Doctor verified ✓', AppColors.success);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: const Text('Verify',
                      style: TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () async {
                  await dp.setBlocked(doctor.id, true);
                  showSnack(context, 'Doctor blocked', AppColors.error);
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: const Text('Block',
                      style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w700,
                          fontSize: 12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
