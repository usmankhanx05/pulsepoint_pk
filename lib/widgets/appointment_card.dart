import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/appointment_models.dart';
import '../models/doctor_models.dart';
import '../models/user_models.dart';
import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/doctor_provider.dart';
import '../constants/app_colors.dart';
import '../utils/helpers.dart';
import 'common_widgets.dart';

class AppointmentList extends StatelessWidget {
  final List<Appointment> appts;
  final bool canCancel;
  final UserRole role;
  const AppointmentList({
    required this.appts,
    required this.canCancel,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    if (appts.isEmpty) {
      return EmptyState(
        Icons.calendar_today_rounded,
        'No appointments',
        role == UserRole.doctor
            ? 'No appointments yet'
            : 'Book your first appointment',
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        final auth = context.read<AuthProvider>();
        final ap = context.read<AppointmentProvider>();
        if (auth.role == UserRole.patient && auth.currentUser != null) {
          await ap.loadPatientAppointments(auth.currentUser!.id);
        } else if (auth.role == UserRole.doctor) {
          final dp = context.read<DoctorProvider>();
          final doc = dp.getDoctorByUserId(auth.currentUser?.id ?? '');
          if (doc != null && doc.id.isNotEmpty) {
            await ap.loadDoctorAppointments(doc.id);
          }
        } else {
          await ap.loadAllAppointments();
        }
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: appts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) => AppointmentCard(
          appt: appts[i],
          canCancel: canCancel,
          role: role,
        ),
      ),
    );
  }
}

class AppointmentCard extends StatelessWidget {
  final Appointment appt;
  final bool canCancel;
  final UserRole role;
  const AppointmentCard({
    required this.appt,
    this.canCancel = false,
    this.role = UserRole.patient,
  });

  Color get _stColor {
    switch (appt.status) {
      case AppointmentStatus.pending:
        return AppColors.pending;
      case AppointmentStatus.confirmed:
        return AppColors.confirmed;
      case AppointmentStatus.completed:
        return AppColors.completed;
      case AppointmentStatus.cancelled:
        return AppColors.cancelled;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    role == UserRole.doctor
                        ? Icons.person_rounded
                        : Icons.medical_services_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role == UserRole.doctor
                            ? appt.patientName
                            : appt.doctorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        appt.specialty,
                        style: const TextStyle(
                          color: AppColors.textMid,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _stColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    appt.status.name.toUpperCase(),
                    style: TextStyle(
                      color: _stColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                _AM(
                  Icons.calendar_today_rounded,
                  '${appt.date.day}/${appt.date.month}/${appt.date.year}',
                ),
                const SizedBox(width: 16),
                _AM(Icons.access_time_rounded, appt.timeSlot),
                const Spacer(),
                Text(
                  'PKR ${appt.fee}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            if ((appt.notes ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.notes_rounded,
                      size: 13, color: AppColors.textLight),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      appt.notes!,
                      style: const TextStyle(
                        color: AppColors.textMid,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (canCancel &&
                (appt.status == AppointmentStatus.pending ||
                    appt.status == AppointmentStatus.confirmed)) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _confirmCancel(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: const Text(
                    'Cancel Appointment',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ),
            ],
            if (role == UserRole.doctor &&
                appt.status == AppointmentStatus.pending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await context
                            .read<AppointmentProvider>()
                            .updateStatus(appt.id, AppointmentStatus.cancelled);
                        showSnack(context, 'Declined', AppColors.error);
                      },
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: const Text('Decline'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await context
                            .read<AppointmentProvider>()
                            .updateStatus(appt.id, AppointmentStatus.confirmed);
                        showSnack(context, 'Confirmed ✓', AppColors.success);
                      },
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Confirm'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (role == UserRole.doctor &&
                appt.status == AppointmentStatus.confirmed) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await context
                        .read<AppointmentProvider>()
                        .updateStatus(appt.id, AppointmentStatus.completed);
                    showSnack(
                        context, 'Marked as completed ✓', AppColors.completed);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.completed,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text('Mark Completed'),
                ),
              ),
            ],
          ],
        ),
      );

  void _confirmCancel(BuildContext ctx) => showDialog(
        context: ctx,
        builder: (_) => AlertDialog(
          title: const Text(
            'Cancel Appointment?',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: const Text(
            'Are you sure? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Keep'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await ctx
                    .read<AppointmentProvider>()
                    .updateStatus(appt.id, AppointmentStatus.cancelled);
                showSnack(ctx, 'Appointment cancelled', AppColors.error);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
}

class _AM extends StatelessWidget {
  final IconData icon;
  final String text;
  const _AM(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 13, color: AppColors.textLight),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textMid,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
}

class UpcomingBanner extends StatelessWidget {
  final Appointment appt;
  final List<DoctorProfile> doctors;
  const UpcomingBanner({required this.appt, required this.doctors});

  @override
  Widget build(BuildContext context) {
    DoctorProfile? doc;
    try {
      doc = doctors.firstWhere((d) => d.id == appt.doctorId);
    } catch (_) {}
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF0A54C7)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.medical_services_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appt.doctorName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  doc?.specialty ?? appt.specialty,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      color: Colors.white70,
                      size: 13,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${appt.date.day}/${appt.date.month}/${appt.date.year} · ${appt.timeSlot}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                if ((appt.notes ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Note: ${appt.notes}',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              appt.status.name[0].toUpperCase() + appt.status.name.substring(1),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
