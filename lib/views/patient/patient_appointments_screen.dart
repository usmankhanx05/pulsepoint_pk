import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_models.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../constants/app_colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/appointment_card.dart';

class PatientAppointmentsScreen extends StatefulWidget {
  const PatientAppointmentsScreen({super.key});

  @override
  State<PatientAppointmentsScreen> createState() => _PatApptState();
}

class _PatApptState extends State<PatientAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AppointmentProvider>();
    final auth = context.read<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () =>
                  ap.loadPatientAppointments(auth.currentUser?.id ?? ''))
        ],
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMid,
          indicatorColor: AppColors.primary,
          tabs: [
            Tab(text: 'Upcoming (${ap.upcoming.length})'),
            Tab(text: 'Past'),
            const Tab(text: 'All'),
          ],
        ),
      ),
      body: ap.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tab,
              children: [
                AppointmentList(
                    appts: ap.upcoming,
                    canCancel: true,
                    role: UserRole.patient),
                AppointmentList(
                    appts: ap.past, canCancel: false, role: UserRole.patient),
                AppointmentList(
                    appts: ap.appointments,
                    canCancel: true,
                    role: UserRole.patient),
              ],
            ),
    );
  }
}
