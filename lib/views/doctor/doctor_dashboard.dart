import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/doctor_models.dart';
import '../../models/user_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/notification_provider.dart';
import '../../services/supabase_service.dart';
import '../../constants/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/appointment_card.dart';
import 'doctor_appointments_screen.dart';
import 'doctor_slot_manager_screen.dart';
import 'doctor_slot_manager_screen.dart';

class DoctorDashboard extends StatelessWidget {
  const DoctorDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final ap = context.watch<AppointmentProvider>();
    final dp = context.watch<DoctorProvider>();
    final np = context.watch<NotificationProvider>();
    final doc = dp.getDoctorByUserId(auth.currentUser?.id ?? '');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          await dp.loadDoctors();
          DoctorProfile? d = dp.getDoctorByUserId(auth.currentUser?.id ?? '');
          d ??= await DB.getDoctorByUserId(auth.currentUser?.id ?? '');
          if (d != null && d.id.isNotEmpty) {
            await ap.loadDoctorAppointments(d.id);
          }
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              floating: false,
              automaticallyImplyLeading: false,
              backgroundColor: AppColors.doctorPrimary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.doctorPrimary, Color(0xFF0B6EFE)],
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
                                    const Text('Doctor Portal',
                                        style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Text(auth.currentUser?.name ?? 'Doctor',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w800)),
                                    Text(
                                        doc != null && doc.specialty.isNotEmpty
                                            ? doc.specialty
                                            : 'Complete your profile →',
                                        style: const TextStyle(
                                            color: Colors.white60,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                              Stack(
                                children: [
                                  GestureDetector(
                                    onTap: () => _showNotifs(context, np),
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
                                  if (np.unreadCount > 0)
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                            color: AppColors.error,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                                color: Colors.white,
                                                width: 1.5)),
                                        child: Center(
                                          child: Text('${np.unreadCount}',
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
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _DM('Today', '${ap.todayAppts.length}'),
                              const SizedBox(width: 16),
                              _DM('This Week', '${ap.thisWeekAppts.length}'),
                              const SizedBox(width: 16),
                              _DM('Pending', '${ap.pending.length}'),
                              const SizedBox(width: 16),
                              _DM('Earnings', 'PKR ${ap.totalEarnings}'),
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
                    if (doc == null || doc.specialty.isEmpty)
                      Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: AppColors.warning.withOpacity(0.3))),
                        child: const Row(
                          children: [
                            Icon(Icons.warning_amber_rounded,
                                color: AppColors.warning, size: 22),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Profile Incomplete',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.warning)),
                                  Text(
                                      'Go to Profile tab and fill in your details to start receiving appointments.',
                                      style: TextStyle(
                                          color: AppColors.textMid,
                                          fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SectionHeader('Quick Actions', null, null),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      children: [
                        QuickAction(
                            icon: Icons.schedule_rounded,
                            label: 'Schedule',
                            color: AppColors.doctorPrimary,
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const DoctorSlotManagerScreen()))),
                        QuickAction(
                            icon: Icons.pending_actions_rounded,
                            label: 'Pending\n(${ap.pending.length})',
                            color: AppColors.warning,
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const DoctorApptScreen()))),
                        QuickAction(
                            icon: Icons.check_circle_outline_rounded,
                            label: 'Confirmed',
                            color: AppColors.confirmed,
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const DoctorApptScreen()))),
                        QuickAction(
                            icon: Icons.bar_chart_rounded,
                            label: 'Earnings',
                            color: AppColors.success,
                            onTap: () => _showEarnings(context, ap)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.6,
                      children: [
                        _DSC('Today\'s Appointments', '${ap.todayAppts.length}',
                            Icons.today_rounded, AppColors.primary),
                        _DSC('Pending Approvals', '${ap.pending.length}',
                            Icons.pending_actions_rounded, AppColors.warning),
                        _DSC('Total Completed', '${ap.totalCompleted}',
                            Icons.check_circle_rounded, AppColors.success),
                        _DSC('Total Earnings', 'PKR ${ap.totalEarnings}',
                            Icons.payments_rounded, AppColors.secondary),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const SectionHeader('Today\'s Schedule', null, null),
                    const SizedBox(height: 12),
                    if (ap.isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (ap.todayAppts.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14)),
                        child: const Row(
                          children: [
                            Icon(Icons.event_available_rounded,
                                color: AppColors.success, size: 28),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                  'No appointments today. Enjoy your day! 🌟',
                                  style: TextStyle(color: AppColors.textMid)),
                            ),
                          ],
                        ),
                      )
                    else
                      ...ap.todayAppts.map((a) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppointmentCard(
                              appt: a,
                              canCancel: true,
                              role: UserRole.doctor))),
                    const SizedBox(height: 24),
                    SectionHeader(
                        'Pending Approvals (${ap.pending.length})', null, null),
                    const SizedBox(height: 12),
                    if (ap.pending.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: AppColors.success.withOpacity(0.2))),
                        child: const Row(
                          children: [
                            Icon(Icons.check_circle_rounded,
                                color: AppColors.success, size: 22),
                            SizedBox(width: 10),
                            Text('All caught up! No pending approvals.',
                                style: TextStyle(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    else
                      ...ap.pending.map((a) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppointmentCard(
                              appt: a,
                              canCancel: true,
                              role: UserRole.doctor))),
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

  void _showEarnings(BuildContext ctx, AppointmentProvider ap) {
    showModalBottomSheet(
        context: ctx,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (_) => Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.textLight,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 16),
                  const Text('Earnings Overview',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [
                          AppColors.doctorPrimary,
                          AppColors.primary
                        ]),
                        borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        const Icon(Icons.payments_rounded,
                            color: Colors.white, size: 32),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total Earnings',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                            Text('PKR ${ap.totalEarnings}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            children: [
                              const Icon(Icons.check_circle_rounded,
                                  color: AppColors.success, size: 24),
                              const SizedBox(height: 6),
                              Text('${ap.totalCompleted}',
                                  style: const TextStyle(
                                      color: AppColors.success,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800)),
                              const Text('Completed',
                                  style: TextStyle(
                                      color: AppColors.textMid, fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            children: [
                              const Icon(Icons.calendar_today_rounded,
                                  color: AppColors.primary, size: 24),
                              const SizedBox(height: 6),
                              Text('${ap.appointments.length}',
                                  style: const TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800)),
                              const Text('Total Appts',
                                  style: TextStyle(
                                      color: AppColors.textMid, fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ));
  }
}

class _DM extends StatelessWidget {
  final String l, v;
  const _DM(this.l, this.v);
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(v,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800)),
          Text(l, style: const TextStyle(color: Colors.white60, fontSize: 10)),
        ],
      );
}

class _DSC extends StatelessWidget {
  final String l, v;
  final IconData icon;
  final Color color;
  const _DSC(this.l, this.v, this.icon, this.color);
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v,
                    style: TextStyle(
                        color: color,
                        fontSize: 18,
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
