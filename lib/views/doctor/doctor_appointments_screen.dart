import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/appointment_models.dart';
import '../../models/user_models.dart';
import '../../providers/appointment_provider.dart';
import '../../constants/app_colors.dart';
import '../../widgets/appointment_card.dart';

class DoctorApptScreen extends StatefulWidget {
  const DoctorApptScreen({super.key});

  @override
  State<DoctorApptScreen> createState() => _DocApptState();
}

class _DocApptState extends State<DoctorApptScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AppointmentProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Appointments')),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tab,
              labelColor: AppColors.doctorPrimary,
              unselectedLabelColor: AppColors.textMid,
              indicatorColor: AppColors.doctorPrimary,
              tabs: [
                Tab(text: 'All (${ap.appointments.length})'),
                Tab(text: 'Pending (${ap.pending.length})'),
                const Tab(text: 'Confirmed'),
                const Tab(text: 'Completed'),
              ],
            ),
          ),
          Expanded(
            child: ap.isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tab,
                    children: [
                      AppointmentList(
                          appts: ap.appointments,
                          canCancel: true,
                          role: UserRole.doctor),
                      AppointmentList(
                          appts: ap.pending,
                          canCancel: true,
                          role: UserRole.doctor),
                      AppointmentList(
                          appts: ap.appointments
                              .where((a) =>
                                  a.status == AppointmentStatus.confirmed)
                              .toList(),
                          canCancel: true,
                          role: UserRole.doctor),
                      AppointmentList(
                          appts: ap.past
                              .where((a) =>
                                  a.status == AppointmentStatus.completed)
                              .toList(),
                          canCancel: false,
                          role: UserRole.doctor),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
