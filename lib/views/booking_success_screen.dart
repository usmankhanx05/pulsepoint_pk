import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class BookingSuccessScreen extends StatelessWidget {
  final String doctorName, specialty, clinicName, timeSlot;
  final DateTime date;
  final int fee;
  const BookingSuccessScreen(
      {super.key,
      required this.doctorName,
      required this.specialty,
      required this.clinicName,
      required this.date,
      required this.timeSlot,
      required this.fee});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      shape: BoxShape.circle),
                  child: const Icon(Icons.check_circle_rounded,
                      color: AppColors.success, size: 60),
                ),
                const SizedBox(height: 28),
                const Text('Appointment Requested! 🎉',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark),
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                const Text(
                    'Your request has been sent. The doctor will confirm shortly. You\'ll receive a notification.',
                    style: TextStyle(
                        fontSize: 14, color: AppColors.textMid, height: 1.6),
                    textAlign: TextAlign.center),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 20)
                      ]),
                  child: Column(
                    children: [
                      _BR('Doctor', doctorName),
                      const Divider(height: 20),
                      _BR('Specialty', specialty),
                      const Divider(height: 20),
                      _BR('Clinic', clinicName),
                      const Divider(height: 20),
                      _BR('Date', '${date.day}/${date.month}/${date.year}'),
                      const Divider(height: 20),
                      _BR('Time', timeSlot),
                      const Divider(height: 20),
                      _BR('Status', 'Pending Approval',
                          valueColor: AppColors.warning),
                      const Divider(height: 20),
                      _BR('Fee', fee > 0 ? 'PKR $fee' : 'Free',
                          valueColor: AppColors.primary),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () =>
                        Navigator.popUntil(context, (r) => r.isFirst),
                    child: const Text('Back to Home'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _BR extends StatelessWidget {
  final String label, value;
  final Color? valueColor;
  const _BR(this.label, this.value, {this.valueColor});
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(label,
              style: const TextStyle(color: AppColors.textMid, fontSize: 13)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  color: valueColor ?? AppColors.textDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 13)),
        ],
      );
}
