import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/doctor_models.dart';
import '../models/user_models.dart';
import '../providers/auth_provider.dart';
import '../providers/doctor_provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/admin_provider.dart';
import '../constants/app_colors.dart';
import '../services/supabase_service.dart';
import 'onboarding_screen.dart';
import 'patient/patient_main_screen.dart';
import 'doctor/doctor_main_screen.dart';
import 'admin/admin_main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _scale = Tween<double>(begin: 0.7, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
    _boot();
  }

  Future<void> _boot() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    await auth.restoreSession();
    if (!mounted) return;
    if (auth.isLoggedIn) {
      _navByRole(auth.role!);
    } else {
      _go(const OnboardingScreen());
    }
  }

  void _go(Widget w) =>
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => w));

  Future<void> _navByRole(UserRole role) async {
    final dp = context.read<DoctorProvider>();
    final ap = context.read<AppointmentProvider>();
    final np = context.read<NotificationProvider>();
    final auth = context.read<AuthProvider>();
    await dp.loadDoctors();
    await np.load(auth.currentUser!.id);
    switch (role) {
      case UserRole.patient:
        await ap.loadPatientAppointments(auth.currentUser!.id);
        _go(const PatientMainScreen());
        break;
      case UserRole.doctor:
        await dp.loadDoctors();
        DoctorProfile? doc = dp.getDoctorByUserId(auth.currentUser!.id);
        doc ??= await DB.getDoctorByUserId(auth.currentUser!.id);
        if (doc != null && doc.id.isNotEmpty) {
          await ap.loadDoctorAppointments(doc.id);
        }
        if (mounted) _go(const DoctorMainScreen());
        break;
      case UserRole.admin:
        await ap.loadAllAppointments();
        await dp.loadAdminDoctors();
        context.read<AdminProvider>().loadStats();
        _go(const AdminMainScreen());
        break;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
          body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [Color(0xFF0B6EFE), Color(0xFF00C2A8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight)),
        child: SafeArea(
            child: Center(
                child: FadeTransition(
                    opacity: _fade,
                    child: ScaleTransition(
                        scale: _scale,
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
                                        blurRadius: 30,
                                        offset: const Offset(0, 10))
                                  ]),
                              child: const Center(
                                  child: Icon(Icons.favorite_rounded,
                                      color: AppColors.primary, size: 54))),
                          const SizedBox(height: 24),
                          const Text('PulsePoint',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1)),
                          const SizedBox(height: 6),
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 4),
                              decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20)),
                              child: const Text(
                                  'Pakistan\'s Premier Health Platform',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500))),
                          const SizedBox(height: 60),
                          const SizedBox(
                              width: 32,
                              height: 32,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5)),
                        ]))))),
      ));
}
