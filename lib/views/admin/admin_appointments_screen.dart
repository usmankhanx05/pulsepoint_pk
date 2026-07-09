import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_models.dart';
import '../../providers/appointment_provider.dart';
import '../../constants/app_colors.dart';
import '../../widgets/appointment_card.dart';
import '../../widgets/common_widgets.dart';

class AdminApptsScreen extends StatelessWidget {
  const AdminApptsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<AppointmentProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Appointments'),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: ap.loadAllAppointments)
        ],
      ),
      body: ap.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ap.appointments.isEmpty
              ? const EmptyState(Icons.calendar_today_rounded,
                  'No appointments yet', 'Appointments will appear here')
              : RefreshIndicator(
                  onRefresh: ap.loadAllAppointments,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: ap.appointments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => AppointmentCard(
                      appt: ap.appointments[i],
                      canCancel: false,
                      role: UserRole.admin,
                    ),
                  ),
                ),
    );
  }
}
