import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/doctor_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../services/supabase_service.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_data.dart';
import '../../utils/helpers.dart';

class DoctorSlotManagerScreen extends StatefulWidget {
  const DoctorSlotManagerScreen({super.key});

  @override
  State<DoctorSlotManagerScreen> createState() => _SlotManagerState();
}

class _SlotManagerState extends State<DoctorSlotManagerScreen> {
  List<String> _days = [];
  List<String> _slots = [];
  bool _available = true;
  bool _saving = false;
  bool _loaded = false;

  final List<String> _allDays = AppData.allDays;
  final List<String> _allSlots = [
    '07:00 AM',
    '07:30 AM',
    '08:00 AM',
    '08:30 AM',
    '09:00 AM',
    '09:30 AM',
    '10:00 AM',
    '10:30 AM',
    '11:00 AM',
    '11:30 AM',
    '12:00 PM',
    '12:30 PM',
    '01:00 PM',
    '01:30 PM',
    '02:00 PM',
    '02:30 PM',
    '03:00 PM',
    '03:30 PM',
    '04:00 PM',
    '04:30 PM',
    '05:00 PM',
    '05:30 PM',
    '06:00 PM',
    '06:30 PM',
    '07:00 PM',
    '08:00 PM',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    final dp = context.read<DoctorProvider>();
    DoctorProfile? doc = dp.getDoctorByUserId(auth.currentUser?.id ?? '');
    doc ??= await DB.getDoctorByUserId(auth.currentUser?.id ?? '');
    if (doc != null) {
      setState(() {
        _days = List.from(doc!.availableDays);
        _slots = List.from(doc.timeSlots);
        _available = doc.available;
      });
    } else {
      setState(() {
        _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
        _slots = ['09:00 AM', '10:00 AM', '11:00 AM', '02:00 PM', '03:00 PM'];
      });
    }
    setState(() => _loaded = true);
  }

  Future<void> _save() async {
    if (_days.isEmpty) {
      showSnack(context, 'Please select at least one available day',
          AppColors.warning);
      return;
    }
    if (_slots.isEmpty) {
      showSnack(
          context, 'Please select at least one time slot', AppColors.warning);
      return;
    }
    setState(() => _saving = true);
    final auth = context.read<AuthProvider>();
    final dp = context.read<DoctorProvider>();
    try {
      await dp.saveDoctorProfile(auth.currentUser!.id, {
        'available': _available,
        'available_days': _days,
        'time_slots': _slots,
      });
      if (mounted)
        showSnack(
            context,
            '✓ Schedule saved! Patients can now book your slots.',
            AppColors.success);
    } catch (e) {
      if (mounted)
        showSnack(
            context,
            'Save failed: ${e.toString().replaceAll('Exception: ', '')}',
            AppColors.error);
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Schedule'),
        backgroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.doctorPrimary))
                : const Icon(Icons.save_rounded,
                    color: AppColors.doctorPrimary, size: 18),
            label: Text(_saving ? 'Saving...' : 'Save',
                style: const TextStyle(
                    color: AppColors.doctorPrimary,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Availability toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04), blurRadius: 10)
                  ]),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color:
                            (_available ? AppColors.success : AppColors.error)
                                .withOpacity(0.1),
                        shape: BoxShape.circle),
                    child: Icon(
                        _available
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: _available ? AppColors.success : AppColors.error,
                        size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Accepting Appointments',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.textDark)),
                        Text(
                            _available
                                ? 'You appear in patient search'
                                : 'Hidden from patient search',
                            style: TextStyle(
                                color: _available
                                    ? AppColors.success
                                    : AppColors.error,
                                fontSize: 12)),
                      ],
                    ),
                  ),
                  Switch(
                      value: _available,
                      onChanged: (v) => setState(() => _available = v),
                      activeColor: AppColors.success),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Days
            const Text('Available Days',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark)),
            const SizedBox(height: 6),
            const Text('Select days you see patients',
                style: TextStyle(fontSize: 12, color: AppColors.textMid)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _allDays.map((d) {
                final sel = _days.contains(d);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (sel)
                      _days.remove(d);
                    else
                      _days.add(d);
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.doctorPrimary : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: sel
                              ? AppColors.doctorPrimary
                              : AppColors.textLight.withOpacity(0.4),
                          width: 1.5),
                      boxShadow: sel
                          ? [
                              BoxShadow(
                                  color:
                                      AppColors.doctorPrimary.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3))
                            ]
                          : [],
                    ),
                    child: Text(d,
                        style: TextStyle(
                            color: sel ? Colors.white : AppColors.textMid,
                            fontWeight: FontWeight.w700,
                            fontSize: 14)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            // Time Slots
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Time Slots',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark)),
                      Text('Tap to add/remove slots patients can book',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textMid)),
                    ],
                  ),
                ),
                if (_slots.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: AppColors.doctorPrimary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12)),
                    child: Text('${_slots.length} selected',
                        style: const TextStyle(
                            color: AppColors.doctorPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _allSlots.map((s) {
                final sel = _slots.contains(s);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (sel)
                      _slots.remove(s);
                    else
                      _slots.add(s);
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.doctorPrimary : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: sel
                              ? AppColors.doctorPrimary
                              : AppColors.textLight.withOpacity(0.4)),
                    ),
                    child: Text(s,
                        style: TextStyle(
                            color: sel ? Colors.white : AppColors.textDark,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Selected summary
            if (_slots.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: AppColors.success.withOpacity(0.2))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.success, size: 18),
                      const SizedBox(width: 8),
                      Text('${_slots.length} slots on ${_days.length} days',
                          style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _slots
                          .map((s) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                        color: AppColors.success
                                            .withOpacity(0.3))),
                                child: Text(s,
                                    style: const TextStyle(
                                        color: AppColors.textDark,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600)),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.save_rounded),
                label: Text(_saving ? 'Saving Schedule...' : 'Save Schedule'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.doctorPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
