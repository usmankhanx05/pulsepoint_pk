import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/doctor_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../services/supabase_service.dart';
import '../../constants/app_colors.dart';
import 'doctor_dashboard.dart';
import 'doctor_appointments_screen.dart';
import 'doctor_profile_screen.dart';
import 'doctor_settings_screen.dart';

class DoctorMainScreen extends StatefulWidget {
  const DoctorMainScreen({super.key});

  @override
  State<DoctorMainScreen> createState() => _DocMainState();
}

class _DocMainState extends State<DoctorMainScreen> {
  int _tab = 0;
  final AppointmentProvider _docApptProvider = AppointmentProvider();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadForThisDoctor());
  }

  Future<void> _loadForThisDoctor() async {
    if (_loaded) return;
    final auth = context.read<AuthProvider>();
    final dp = context.read<DoctorProvider>();
    if (auth.currentUser == null) return;
    DoctorProfile? doc = dp.getDoctorByUserId(auth.currentUser!.id);
    doc ??= await DB.getDoctorByUserId(auth.currentUser!.id);
    if (doc != null && doc.id.isNotEmpty) {
      await _docApptProvider.loadDoctorAppointments(doc.id);
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _docApptProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      const DoctorDashboard(),
      const DoctorApptScreen(),
      const DoctorProfileScreen(),
      const DoctorSettingsScreen(),
    ];
    return ChangeNotifierProvider<AppointmentProvider>.value(
      value: _docApptProvider,
      child: Scaffold(
        body: IndexedStack(index: _tab, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          backgroundColor: Colors.white,
          indicatorColor: AppColors.doctorPrimary.withOpacity(0.15),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard_rounded,
                    color: AppColors.doctorPrimary),
                label: 'Dashboard'),
            NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined),
                selectedIcon: Icon(Icons.calendar_today_rounded,
                    color: AppColors.doctorPrimary),
                label: 'Appointments'),
            NavigationDestination(
                icon: Icon(Icons.badge_outlined),
                selectedIcon:
                    Icon(Icons.badge_rounded, color: AppColors.doctorPrimary),
                label: 'Profile'),
            NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded,
                    color: AppColors.doctorPrimary),
                label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
