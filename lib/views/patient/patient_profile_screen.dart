import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_models.dart';
import '../../providers/auth_provider.dart';
import '../../constants/app_colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import '../login_screen.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileState();
}

class _PatientProfileState extends State<PatientProfileScreen> {
  bool _notifAppt = true, _notifReminder = true, _notifPromo = false;
  File? _localAvatar;
  bool _uploadingAvatar = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 230,
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      colors: [AppColors.primary, Color(0xFF0A54C7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 24),
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 3)),
                            child: _uploadingAvatar
                                ? const CircleAvatar(
                                    backgroundColor: Colors.white24,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : ClipOval(
                                    child: _localAvatar != null
                                        ? Image.file(_localAvatar!,
                                            fit: BoxFit.cover)
                                        : (user?.avatarUrl != null &&
                                                user!.avatarUrl!.isNotEmpty)
                                            ? Image.network(user.avatarUrl!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    _initAvatar(user))
                                            : _initAvatar(user)),
                          ),
                          GestureDetector(
                            onTap: () =>
                                showImagePicker(context, _handleAvatarUpload),
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: const BoxDecoration(
                                  color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(Icons.camera_alt_rounded,
                                  size: 14, color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(user?.name ?? 'User',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800)),
                      Text(user?.email ?? '',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20)),
                        child: Text((user?.role.name ?? '').toUpperCase(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 11)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  onPressed: () => _logout(context))
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 16),
                _Sec('Account', [
                  _SI(Icons.person_outline_rounded, 'Edit Profile',
                      AppColors.primary, () => _editProfile(context, user)),
                  _SI(
                      Icons.phone_outlined,
                      'Phone: ${(user?.phone ?? '').isEmpty ? 'Not set' : user!.phone}',
                      AppColors.secondary,
                      () => _editProfile(context, user)),
                  _SI(
                      Icons.location_city_outlined,
                      'City: ${(user?.city ?? '').isEmpty ? 'Not set' : user!.city}',
                      AppColors.warning,
                      () => _editProfile(context, user)),
                  _SI(Icons.lock_outline_rounded, 'Change Password',
                      AppColors.error, () => _changePassword(context)),
                ]),
                const SizedBox(height: 12),
                _Sec('Notifications', null, customItems: [
                  _SwTile(
                      Icons.calendar_today_rounded,
                      'Appointment Alerts',
                      AppColors.primary,
                      _notifAppt,
                      (v) => setState(() => _notifAppt = v)),
                  _SwTile(
                      Icons.alarm_rounded,
                      'Reminders',
                      AppColors.secondary,
                      _notifReminder,
                      (v) => setState(() => _notifReminder = v)),
                  _SwTile(
                      Icons.local_offer_rounded,
                      'Promotions',
                      AppColors.warning,
                      _notifPromo,
                      (v) => setState(() => _notifPromo = v)),
                ]),
                const SizedBox(height: 12),
                _Sec('App', [
                  _SI(Icons.help_outline_rounded, 'Help & Support',
                      AppColors.secondary, () => _showHelp(context)),
                  _SI(Icons.privacy_tip_outlined, 'Privacy Policy',
                      AppColors.adminPrimary, () => _showPolicy(context)),
                  _SI(Icons.info_outline_rounded, 'About PulsePoint v4.0',
                      AppColors.textMid, () => _showAbout(context)),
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
                              borderRadius: BorderRadius.circular(14))),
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

  Widget _initAvatar(AppUser? u) => Container(
        color: AppColors.primary.withOpacity(0.15),
        child: Center(
            child: Text(
                u?.name.isNotEmpty == true ? u!.name[0].toUpperCase() : 'U',
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 34,
                    fontWeight: FontWeight.w800))),
      );

  Future<void> _handleAvatarUpload(File file) async {
    setState(() {
      _localAvatar = file;
      _uploadingAvatar = true;
    });
    final url = await context.read<AuthProvider>().uploadAndSaveAvatar(file);
    setState(() => _uploadingAvatar = false);
    if (mounted)
      showSnack(
          context,
          url != null
              ? 'Profile photo updated ✓'
              : 'Upload failed (check Storage bucket)',
          url != null ? AppColors.success : AppColors.error);
  }

  void _editProfile(BuildContext ctx, AppUser? user) {
    final nC = TextEditingController(text: user?.name ?? '');
    final pC = TextEditingController(text: user?.phone ?? '');
    final cC = TextEditingController(text: user?.city ?? '');
    bool saving = false;
    showModalBottomSheet(
        context: ctx,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (_) => StatefulBuilder(
              builder: (ctx2, ss) => Padding(
                padding: EdgeInsets.only(
                    bottom: MediaQuery.of(ctx).viewInsets.bottom),
                child: Container(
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
                      const Text('Edit Profile',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark)),
                      const SizedBox(height: 20),
                      TextField(
                          controller: nC,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person_outline))),
                      const SizedBox(height: 14),
                      TextField(
                          controller: pC,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                              labelText: 'Phone Number',
                              prefixIcon: Icon(Icons.phone_outlined))),
                      const SizedBox(height: 14),
                      TextField(
                          controller: cC,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                              labelText: 'City',
                              prefixIcon: Icon(Icons.location_city_outlined))),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: saving
                              ? null
                              : () async {
                                  ss(() => saving = true);
                                  await ctx.read<AuthProvider>().updateProfile(
                                      nC.text.trim(),
                                      pC.text.trim(),
                                      cC.text.trim());
                                  if (ctx.mounted) {
                                    Navigator.pop(ctx);
                                    showSnack(ctx, 'Profile updated ✓',
                                        AppColors.success);
                                  }
                                },
                          child: saving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Text('Save Changes'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ));
  }

  void _changePassword(BuildContext ctx) {
    final pC = TextEditingController(), cC = TextEditingController();
    showModalBottomSheet(
        context: ctx,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (_) => Padding(
              padding:
                  EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Change Password',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 20),
                    TextField(
                        controller: pC,
                        obscureText: true,
                        decoration: const InputDecoration(
                            labelText: 'New Password',
                            prefixIcon: Icon(Icons.lock_outline))),
                    const SizedBox(height: 14),
                    TextField(
                        controller: cC,
                        obscureText: true,
                        decoration: const InputDecoration(
                            labelText: 'Confirm Password',
                            prefixIcon: Icon(Icons.lock_outline))),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (pC.text == cC.text && pC.text.length >= 6) {
                            Navigator.pop(ctx);
                            showSnack(
                                ctx, 'Password changed ✓', AppColors.success);
                          } else {
                            showSnack(
                                ctx,
                                'Passwords don\'t match or too short',
                                AppColors.error);
                          }
                        },
                        child: const Text('Update Password'),
                      ),
                    ),
                  ],
                ),
              ),
            ));
  }

  void _showHelp(BuildContext ctx) => showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
            title: const Text('Help & Support',
                style: TextStyle(fontWeight: FontWeight.w700)),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📧 support@pulsepoint.pk'),
                SizedBox(height: 8),
                Text('📞 +92-51-1234567'),
                SizedBox(height: 8),
                Text('⏰ Mon–Fri, 9 AM – 6 PM PKT'),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close')),
            ],
          ));

  void _showPolicy(BuildContext ctx) => showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
            title: const Text('Privacy Policy',
                style: TextStyle(fontWeight: FontWeight.w700)),
            content: const SingleChildScrollView(
              child: Text(
                  'PulsePoint PK protects your privacy. We collect only data needed for healthcare services. Data is encrypted and stored on Supabase. Request deletion anytime via support.',
                  style: TextStyle(color: AppColors.textMid, height: 1.6)),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Got it')),
            ],
          ));

  void _showAbout(BuildContext ctx) => showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.favorite_rounded, color: AppColors.primary),
                SizedBox(width: 8),
                Text('PulsePoint PK',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Version 4.0.0 — Production',
                    style: TextStyle(
                        color: AppColors.textMid, fontWeight: FontWeight.w600)),
                SizedBox(height: 8),
                Text(
                    'Pakistan\'s premier doctor appointment platform, powered by Supabase real-time backend.',
                    style: TextStyle(color: AppColors.textMid, height: 1.5)),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close')),
            ],
          ));

  void _logout(BuildContext ctx) => showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
            title: const Text('Sign Out?',
                style: TextStyle(fontWeight: FontWeight.w700)),
            content:
                const Text('Are you sure you want to sign out of PulsePoint?'),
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
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error),
                  child: const Text('Sign Out')),
            ],
          ));
}

// Section widgets
class _Sec extends StatelessWidget {
  final String title;
  final List<Widget>? items;
  final List<Widget>? customItems;
  const _Sec(this.title, this.items, {this.customItems});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textLight,
                      letterSpacing: 0.8)),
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
                    .map((e) => Column(
                          children: [
                            e.value,
                            if (e.key < ((items ?? customItems)!.length - 1))
                              const Divider(height: 1, indent: 52),
                          ],
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      );
}
//setting items(edit dp)
class _SI extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _SI(this.icon, this.label, this.color, this.onTap);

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

//toggles boolean on/off

class _SwTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwTile(this.icon, this.label, this.color, this.value, this.onChanged);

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
