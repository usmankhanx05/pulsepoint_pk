import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_data.dart';
import '../models/doctor_models.dart';
import '../providers/doctor_provider.dart';
import '../providers/notification_provider.dart';
import '../utils/helpers.dart';
import '../views/doctor_detail_screen.dart';
import '../views/doctor_list_screen.dart';

class Avatar extends StatelessWidget {
  final String? url;
  final File? localFile;
  final String name;
  final double size;
  final Color color;
  const Avatar({
    this.url,
    this.localFile,
    required this.name,
    this.size = 80,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (localFile != null) {
      child = Image.file(localFile!, fit: BoxFit.cover);
    } else if (url != null && url!.isNotEmpty) {
      child = Image.network(
        url!,
        fit: BoxFit.cover,
        loadingBuilder: (_, w, p) => p == null
            ? w
            : Center(
                child: CircularProgressIndicator(strokeWidth: 2, color: color)),
        errorBuilder: (_, __, ___) => _initials(),
      );
    } else {
      child = _initials();
    }
    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: color.withOpacity(0.15),
        child: child,
      ),
    );
  }

  Widget _initials() => Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : '?',
          style: TextStyle(
            color: color,
            fontSize: size * 0.38,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message, subtitle;
  const EmptyState(this.icon, this.message, this.subtitle);

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 38),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.textMid, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHeader(this.title, this.action, this.onAction);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                action!,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      );
}

class DoctorCard extends StatelessWidget {
  final DoctorProfile doctor;
  const DoctorCard({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DoctorDetailScreen(doctor: doctor),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  Avatar(
                    url: doctor.photoUrl,
                    name: doctor.name,
                    size: 70,
                    color: AppColors.primary,
                  ),
                  if (doctor.available)
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            doctor.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        if (doctor.isVerified)
                          const Icon(
                            Icons.verified_rounded,
                            color: AppColors.primary,
                            size: 16,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      doctor.specialty.isNotEmpty
                          ? doctor.specialty
                          : 'General',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.textLight,
                          size: 13,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          doctor.city.isNotEmpty ? doctor.city : 'Pakistan',
                          style: const TextStyle(
                            color: AppColors.textMid,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFBBF24),
                          size: 14,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          doctor.rating > 0
                              ? '${doctor.rating.toStringAsFixed(1)}'
                              : 'New',
                          style: const TextStyle(
                            color: AppColors.textMid,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' (${doctor.reviewCount})',
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (doctor.experience > 0) ...[
                          Tag('${doctor.experience} yr exp',
                              AppColors.secondary),
                          const SizedBox(width: 6),
                        ],
                        if (doctor.fee > 0) ...[
                          Tag('PKR ${doctor.fee}', AppColors.primary),
                          const SizedBox(width: 6),
                        ],
                        Tag(
                          doctor.available ? 'Available' : 'Busy',
                          doctor.available
                              ? AppColors.success
                              : AppColors.error,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class Tag extends StatelessWidget {
  final String label;
  final Color color;
  const Tag(this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

class SpecialtyChip extends StatelessWidget {
  final String label, specialty;
  final IconData icon;
  final Color color;
  final BuildContext ctx;
  const SpecialtyChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.specialty,
    required this.ctx,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: GestureDetector(
          onTap: () {
            context.read<DoctorProvider>().filterSpecialty(specialty);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DoctorListScreen()),
            );
          },
          child: Container(
            width: 72,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
}

class QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMid,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
}

class EmergencyRow extends StatelessWidget {
  final String label, number;
  const EmergencyRow(this.label, this.number);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            const Icon(Icons.phone_rounded, color: AppColors.error, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              number,
              style: const TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
}

class NotificationSheet extends StatelessWidget {
  const NotificationSheet();

  @override
  Widget build(BuildContext context) {
    final np = context.watch<NotificationProvider>();
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                'Notifications',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (np.unreadCount > 0)
                TextButton(
                  onPressed: np.markAllRead,
                  child: const Text(
                    'Mark all read',
                    style: TextStyle(color: AppColors.primary, fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          np.notifications.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.notifications_none_rounded,
                        size: 48,
                        color: AppColors.textLight,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No notifications yet',
                        style: TextStyle(color: AppColors.textMid),
                      ),
                    ],
                  ),
                )
              : Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: np.notifications.length,
                    itemBuilder: (_, i) {
                      final n = np.notifications[i];
                      final col = n.type == 'confirmed'
                          ? AppColors.success
                          : n.type == 'cancelled'
                              ? AppColors.error
                              : n.type == 'new_appointment'
                                  ? AppColors.primary
                                  : AppColors.warning;
                      return GestureDetector(
                        onTap: () => np.markRead(n.id),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: n.isRead
                                ? Colors.white
                                : AppColors.primary.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: n.isRead
                                  ? AppColors.background
                                  : AppColors.primary.withOpacity(0.15),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: col.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.notifications_rounded,
                                  color: col,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      n.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    Text(
                                      n.body,
                                      style: const TextStyle(
                                        color: AppColors.textMid,
                                        fontSize: 12,
                                        height: 1.4,
                                      ),
                                    ),
                                    Text(
                                      _ago(n.createdAt),
                                      style: const TextStyle(
                                        color: AppColors.textLight,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!n.isRead)
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }

  String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }
}
