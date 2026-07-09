import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../constants/app_colors.dart';
import '../../widgets/common_widgets.dart';
import '../login_screen.dart';

class DoctorSettingsScreen extends StatefulWidget {
  const DoctorSettingsScreen({super.key});

  @override
  State<DoctorSettingsScreen> createState() => _DocSetState();
}

class _DocSetState extends State<DoctorSettingsScreen> {
  bool _n1 = true, _n2 = true;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final dp = context.watch<DoctorProvider>();
    final user = auth.currentUser;
    final doc = dp.getDoctorByUserId(user?.id ?? '');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 200,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.doctorPrimary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [AppColors.doctorPrimary, AppColors.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Avatar(
                          url: doc?.photoUrl ?? user?.avatarUrl,
                          name: user?.name ?? 'D',
                          size: 80,
                          color: Colors.white),
                      const SizedBox(height: 10),
                      Text(user?.name ?? 'Doctor',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800)),
                      if (doc != null && doc.specialty.isNotEmpty)
                        Text(doc.specialty,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 6),
                      if (doc != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                      color: doc.isVerified
                                          ? AppColors.success
                                          : AppColors.warning,
                                      shape: BoxShape.circle)),
                              const SizedBox(width: 5),
                              Text(
                                  doc.isVerified
                                      ? 'Verified Doctor'
                                      : 'Pending Verification',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                onPressed: () => _logout(context),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 16),
                if (doc != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10)
                          ]),
                      child: Row(
                        children: [
                          _DSt(
                              'Rating',
                              doc.rating > 0
                                  ? '${doc.rating.toStringAsFixed(1)}⭐'
                                  : 'New',
                              AppColors.warning),
                          _Di(),
                          _DSt(
                              'Exp',
                              doc.experience > 0
                                  ? '${doc.experience} yrs'
                                  : 'N/A',
                              AppColors.primary),
                          _Di(),
                          _DSt('Fee', doc.fee > 0 ? 'PKR ${doc.fee}' : 'N/A',
                              AppColors.success),
                          _Di(),
                          _DSt('Reviews', '${doc.reviewCount}',
                              AppColors.secondary),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                if (doc != null && !doc.isVerified)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors.warning.withOpacity(0.3))),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              color: AppColors.warning, size: 22),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Verification Pending',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.warning)),
                                Text(
                                    'Your profile is under admin review. You\'ll be notified once verified.',
                                    style: TextStyle(
                                        color: AppColors.textMid,
                                        fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),

                // Notifications Section
                SettingsSection(
                  'Notifications',
                  null,
                  customItems: [
                    SwitchTile(
                      icon: Icons.calendar_today_rounded,
                      label: 'New Appointment Alerts',
                      color: AppColors.doctorPrimary,
                      value: _n1,
                      onChanged: (v) => setState(() => _n1 = v),
                    ),
                    SwitchTile(
                      icon: Icons.message_outlined,
                      label: 'Patient Messages',
                      color: AppColors.primary,
                      value: _n2,
                      onChanged: (v) => setState(() => _n2 = v),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Support Section
                SettingsSection('Support', [
                  SettingsItem(
                    icon: Icons.help_outline_rounded,
                    label: 'Help & Support',
                    color: AppColors.secondary,
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Doctor Support',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        content: const Text(
                            'Email: doctors@pulsepoint.pk\nPhone: +92-51-1234568'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'))
                        ],
                      ),
                    ),
                  ),
                  SettingsItem(
                    icon: Icons.info_outline_rounded,
                    label: 'About PulsePoint v4.0',
                    color: AppColors.textMid,
                    onTap: () {},
                  ),
                ]),
                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _logout(context),
                      icon: const Icon(Icons.logout_rounded,
                          color: AppColors.error),
                      label: const Text('Sign Out',
                          style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _Di() => Container(
      width: 1,
      height: 36,
      color: AppColors.background,
      margin: const EdgeInsets.symmetric(horizontal: 6));
  Widget _DSt(String l, String v, Color c) => Expanded(
        child: Column(children: [
          Text(v,
              style: TextStyle(
                  color: c, fontWeight: FontWeight.w800, fontSize: 13)),
          Text(l,
              style: const TextStyle(color: AppColors.textLight, fontSize: 11)),
        ]),
      );

  void _logout(BuildContext ctx) => showDialog(
        context: ctx,
        builder: (_) => AlertDialog(
          title: const Text('Sign Out?',
              style: TextStyle(fontWeight: FontWeight.w700)),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await ctx.read<AuthProvider>().logout();
                Navigator.pushAndRemoveUntil(
                    ctx,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text('Sign Out'),
            ),
          ],
        ),
      );
}

// Shared settings UI components (if not already defined elsewhere)
class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget>? items;
  final List<Widget>? customItems;
  const SettingsSection(this.title, this.items, {this.customItems});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                title,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textLight,
                    letterSpacing: 0.8),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04), blurRadius: 10)
                  ]),
              child: Column(
                  children: (items ?? customItems ?? [])
                      .asMap()
                      .entries
                      .map((e) => Column(children: [
                            e.value,
                            if (e.key < ((items ?? customItems)!.length - 1))
                              const Divider(height: 1, indent: 52)
                          ]))
                      .toList()),
            ),
          ],
        ),
      );
}

class SettingsItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const SettingsItem(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 18)),
        title: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                fontSize: 14)),
        trailing:
            const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
        onTap: onTap,
      );
}

class SwitchTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SwitchTile(
      {required this.icon,
      required this.label,
      required this.color,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 18)),
        title: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
                fontSize: 14)),
        trailing:
            Switch(value: value, onChanged: onChanged, activeColor: color),
      );
}
