import 'package:flutter/material.dart';
import 'patient_dashboard.dart';
import 'patient_appointments_screen.dart';
import 'patient_profile_screen.dart';
import '../doctor_list_screen.dart';
import '../map_screen.dart';
import '../../constants/app_colors.dart';

class PatientMainScreen extends StatefulWidget {
  const PatientMainScreen({super.key});

  @override
  State<PatientMainScreen> createState() => _PatientMainState();
}

class _PatientMainState extends State<PatientMainScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const PatientDashboard(),
      const DoctorListScreen(),
      const MapScreen(),
      const PatientAppointmentsScreen(),
      const PatientProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: Colors.white, boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, -4))
        ]),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primary.withOpacity(0.12),
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon:
                    Icon(Icons.home_rounded, color: AppColors.primary),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.search_outlined),
                selectedIcon:
                    Icon(Icons.search_rounded, color: AppColors.primary),
                label: 'Doctors'),
            NavigationDestination(
                icon: Icon(Icons.map_outlined),
                selectedIcon: Icon(Icons.map_rounded, color: AppColors.primary),
                label: 'Map'),
            NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined),
                selectedIcon: Icon(Icons.calendar_today_rounded,
                    color: AppColors.primary),
                label: 'Appointments'),
            NavigationDestination(
                icon: Icon(Icons.person_outlined),
                selectedIcon:
                    Icon(Icons.person_rounded, color: AppColors.primary),
                label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
