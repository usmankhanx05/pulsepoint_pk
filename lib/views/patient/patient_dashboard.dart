import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/notification_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/appointment_card.dart';
import '../../widgets/stat_cards.dart';
import '../doctor_list_screen.dart';
import '../map_screen.dart';
import '../quick_book_screen.dart';
import 'patient_appointments_screen.dart';

class PatientDashboard extends StatelessWidget {
  const PatientDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final appts = context.watch<AppointmentProvider>();
    final docs = context.watch<DoctorProvider>();
    final notifs = context.watch<NotificationProvider>();
    final user = auth.currentUser;
    final tip =
        AppData.healthTips[DateTime.now().day % AppData.healthTips.length];
    final h = DateTime.now().hour;
    final greet = h < 12
        ? 'morning'
        : h < 17
            ? 'afternoon'
            : 'evening';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          if (user != null) await appts.loadPatientAppointments(user.id);
          await docs.loadDoctors();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 190,
              floating: false,
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: AppColors.primary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, Color(0xFF0A54C7)],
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Good $greet, 👋',
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Text(user?.name ?? 'Patient',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800)),
                                    if ((user?.city ?? '').isNotEmpty)
                                      Text(user!.city,
                                          style: const TextStyle(
                                              color: Colors.white60,
                                              fontSize: 12)),
                                  ],
                                ),
                              ),
                              Stack(
                                children: [
                                  GestureDetector(
                                    onTap: () => _showNotifs(context, notifs),
                                    child: Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          shape: BoxShape.circle),
                                      child: const Icon(
                                          Icons.notifications_outlined,
                                          color: Colors.white,
                                          size: 22),
                                    ),
                                  ),
                                  if (notifs.unreadCount > 0)
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                            color: AppColors.error,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.white,
                                                width: 1.5)),
                                        child: Center(
                                          child: Text(
                                              '${notifs.unreadCount > 9 ? '9+' : notifs.unreadCount}',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800)),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const DoctorListScreen())),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12)),
                              child: const Row(
                                children: [
                                  Icon(Icons.search_rounded,
                                      color: AppColors.textLight, size: 20),
                                  SizedBox(width: 8),
                                  Text('Search doctors, specialties, cities...',
                                      style: TextStyle(
                                          color: AppColors.textLight,
                                          fontSize: 13)),
                                ],
                              ),
                            ),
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
                    Row(
                      children: [
                        StatCard(
                            icon: Icons.calendar_today_rounded,
                            label: 'Upcoming',
                            value: '${appts.upcoming.length}',
                            color: AppColors.primary),
                        const SizedBox(width: 12),
                        StatCard(
                            icon: Icons.check_circle_rounded,
                            label: 'Completed',
                            value: '${appts.totalCompleted}',
                            color: AppColors.success),
                        const SizedBox(width: 12),
                        StatCard(
                            icon: Icons.people_alt_rounded,
                            label: 'Doctors',
                            value: '${docs.doctors.length}',
                            color: AppColors.secondary),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (appts.upcoming.isNotEmpty) ...[
                      SectionHeader('Next Appointment', 'View All', () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const PatientAppointmentsScreen()));
                      }),
                      const SizedBox(height: 12),
                      UpcomingBanner(
                          appt: appts.upcoming.first, doctors: docs.doctors),
                      const SizedBox(height: 24),
                    ],
                    SectionHeader('Quick Actions', null, null),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      children: [
                        QuickAction(
                            icon: Icons.add_circle_rounded,
                            label: 'Book Now',
                            color: AppColors.primary,
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const QuickBookScreen()))),
                        QuickAction(
                            icon: Icons.calendar_today_rounded,
                            label: 'My Appts',
                            color: AppColors.secondary,
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const PatientAppointmentsScreen()))),
                        QuickAction(
                            icon: Icons.map_rounded,
                            label: 'Map',
                            color: const Color(0xFF7C3AED),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const MapScreen()))),
                        QuickAction(
                            icon: Icons.emergency_rounded,
                            label: 'Emergency',
                            color: AppColors.error,
                            onTap: () => _showEmergency(context)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: AppColors.secondary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppColors.secondary.withOpacity(0.2))),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                                color: AppColors.secondary.withOpacity(0.15),
                                shape: BoxShape.circle),
                            child: const Icon(Icons.tips_and_updates_rounded,
                                color: AppColors.secondary, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Health Tip of the Day',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: AppColors.textDark)),
                                const SizedBox(height: 2),
                                Text(tip,
                                    style: const TextStyle(
                                        color: AppColors.textMid,
                                        fontSize: 12,
                                        height: 1.4)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SectionHeader('Browse Specialties', 'All', () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const DoctorListScreen()));
                    }),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 90,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          SpecialtyChip(
                              label: 'Cardiology',
                              icon: Icons.favorite_rounded,
                              color: const Color(0xFFFF6B6B),
                              specialty: 'Cardiologist',
                              ctx:
                                  context), // ✅ fixed: use ctx instead of context
                          SpecialtyChip(
                              label: 'Neurology',
                              icon: Icons.psychology_rounded,
                              color: const Color(0xFF6366F1),
                              specialty: 'Neurologist',
                              ctx: context),
                          SpecialtyChip(
                              label: 'Pediatrics',
                              icon: Icons.child_care_rounded,
                              color: const Color(0xFF22C55E),
                              specialty: 'Pediatrician',
                              ctx: context),
                          SpecialtyChip(
                              label: 'Dermatology',
                              icon: Icons.face_retouching_natural_rounded,
                              color: const Color(0xFFF59E0B),
                              specialty: 'Dermatologist',
                              ctx: context),
                          SpecialtyChip(
                              label: 'Orthopedics',
                              icon: Icons.accessibility_new_rounded,
                              color: const Color(0xFF0891B2),
                              specialty: 'Orthopedic Surgeon',
                              ctx: context),
                          SpecialtyChip(
                              label: 'Gynecology',
                              icon: Icons.pregnant_woman_rounded,
                              color: const Color(0xFFEC4899),
                              specialty: 'Gynecologist',
                              ctx: context),
                          SpecialtyChip(
                              label: 'Psychiatry',
                              icon: Icons.self_improvement_rounded,
                              color: const Color(0xFF7C3AED),
                              specialty: 'Psychiatrist',
                              ctx: context),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SectionHeader('Top Rated Doctors', 'See All', () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const DoctorListScreen()));
                    }),
                    const SizedBox(height: 12),
                    if (docs.isLoading)
                      const Center(
                          child: Padding(
                              padding: EdgeInsets.all(32),
                              child: CircularProgressIndicator()))
                    else if (docs.doctors.isEmpty)
                      const EmptyState(
                          Icons.medical_services_rounded,
                          'No doctors yet',
                          'Doctors will appear once they join')
                    else
                      ...docs.doctors.take(4).map((d) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: DoctorCard(doctor: d))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotifs(BuildContext ctx, NotificationProvider np) {
    showModalBottomSheet(
        context: ctx,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (_) => ChangeNotifierProvider.value(
            value: np, child: const NotificationSheet()));
  }

  void _showEmergency(BuildContext ctx) {
    showDialog(
        context: ctx,
        builder: (_) => AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.emergency_rounded, color: AppColors.error),
                  SizedBox(width: 8),
                  Text('Emergency Contacts',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EmergencyRow('Rescue 1122', '1122'),
                  EmergencyRow('Edhi Foundation', '115'),
                  EmergencyRow('Chippa Welfare', '1020'),
                  EmergencyRow('Police', '15'),
                  EmergencyRow('Edhi Ambulance', '115'),
                ],
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close')),
              ],
            ));
  }
}
