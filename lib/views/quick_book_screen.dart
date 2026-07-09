import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/doctor_models.dart';
import '../providers/doctor_provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_data.dart';
import '../widgets/common_widgets.dart';
import 'doctor_detail_screen.dart';

class QuickBookScreen extends StatefulWidget {
  const QuickBookScreen({super.key});

  @override
  State<QuickBookScreen> createState() => _QuickBookState();
}

class _QuickBookState extends State<QuickBookScreen> {
  String _searchQuery = '';
  String _selectedSpecialty = 'All';

  @override
  Widget build(BuildContext context) {
    final dp = context.watch<DoctorProvider>();
    List<DoctorProfile> filtered = dp.doctors.where((d) {
      final q = _searchQuery.toLowerCase();
      final mQ = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q);
      final mS =
          _selectedSpecialty == 'All' || d.specialty == _selectedSpecialty;
      return mQ && mS && d.available && d.timeSlots.isNotEmpty;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Book an Appointment'),
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              children: [
                TextField(
                  onChanged: (q) => setState(() => _searchQuery = q),
                  decoration: const InputDecoration(
                      hintText: 'Search by doctor name or specialty...',
                      prefixIcon: Icon(Icons.search_rounded,
                          color: AppColors.textLight)),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['All', ...AppData.specialties.skip(1)]
                        .map((s) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedSpecialty = s),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _selectedSpecialty == s
                                        ? AppColors.primary
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                        color: _selectedSpecialty == s
                                            ? AppColors.primary
                                            : AppColors.textLight
                                                .withOpacity(0.4)),
                                  ),
                                  child: Text(s,
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: _selectedSpecialty == s
                                              ? Colors.white
                                              : AppColors.textMid)),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: dp.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? EmptyState(
                        Icons.person_search_rounded,
                        'No available doctors',
                        _searchQuery.isEmpty
                            ? 'Doctors will appear here once they set up their schedule'
                            : 'Try a different search')
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final doc = filtered[i];
                          return GestureDetector(
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        DoctorDetailScreen(doctor: doc))),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 14,
                                        offset: const Offset(0, 4))
                                  ]),
                              child: Row(
                                children: [
                                  Stack(
                                    children: [
                                      Avatar(
                                          url: doc.photoUrl,
                                          name: doc.name,
                                          size: 64,
                                          color: AppColors.primary),
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: Container(
                                          width: 14,
                                          height: 14,
                                          decoration: BoxDecoration(
                                              color: AppColors.success,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.white,
                                                  width: 2)),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                                child: Text(doc.name,
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 14,
                                                        color: AppColors
                                                            .textDark))),
                                            if (doc.isVerified)
                                              const Icon(Icons.verified_rounded,
                                                  color: AppColors.primary,
                                                  size: 15),
                                          ],
                                        ),
                                        Text(
                                            doc.specialty.isNotEmpty
                                                ? doc.specialty
                                                : 'General',
                                            style: const TextStyle(
                                                color: AppColors.primary,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                                Icons.location_on_rounded,
                                                size: 12,
                                                color: AppColors.textLight),
                                            Text(
                                                ' ${doc.city.isNotEmpty ? doc.city : 'Pakistan'}',
                                                style: const TextStyle(
                                                    color: AppColors.textMid,
                                                    fontSize: 12)),
                                            const SizedBox(width: 10),
                                            const Icon(Icons.star_rounded,
                                                size: 13,
                                                color: Color(0xFFFBBF24)),
                                            Text(
                                                ' ${doc.rating > 0 ? doc.rating.toStringAsFixed(1) : 'New'}',
                                                style: const TextStyle(
                                                    color: AppColors.textMid,
                                                    fontSize: 12,
                                                    fontWeight:
                                                        FontWeight.w600)),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Tag('PKR ${doc.fee > 0 ? doc.fee : "Free"}',
                                                AppColors.primary),
                                            const SizedBox(width: 6),
                                            Tag('${doc.timeSlots.length} slots',
                                                AppColors.secondary),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: const Text('Book',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
          ),
        ],
      ),
    );
  }
}
