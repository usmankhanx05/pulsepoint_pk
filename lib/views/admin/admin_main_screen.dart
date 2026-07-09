import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'admin_dashboard.dart';
import 'admin_doctors_screen.dart';
import 'admin_appointments_screen.dart';
import '../patient/patient_profile_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainState();
}

class _AdminMainState extends State<AdminMainScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const AdminDashboard(),
      const AdminDoctorsScreen(),
      const AdminApptsScreen(),
      const PatientProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.adminPrimary.withOpacity(0.15),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon:
                  Icon(Icons.dashboard_rounded, color: AppColors.adminPrimary),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.medical_services_outlined),
              selectedIcon: Icon(Icons.medical_services_rounded,
                  color: AppColors.adminPrimary),
              label: 'Doctors'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded,
                  color: AppColors.adminPrimary),
              label: 'Appointments'),
          NavigationDestination(
              icon: Icon(Icons.manage_accounts_outlined),
              selectedIcon: Icon(Icons.manage_accounts_rounded,
                  color: AppColors.adminPrimary),
              label: 'Settings'),
        ],
      ),
    );
  }
}
