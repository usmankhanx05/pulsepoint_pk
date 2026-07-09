import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/doctor_provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_data.dart';
import '../widgets/common_widgets.dart';
import 'doctor_detail_screen.dart';

class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({super.key});

  @override
  State<DoctorListScreen> createState() => _DocListState();
}

class _DocListState extends State<DoctorListScreen> {
  final _sc = TextEditingController();

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dp = context.watch<DoctorProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Doctors'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _sc,
                  onChanged: (q) {
                    dp.search(q);
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'Search doctors, specialties, cities...',
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppColors.textLight),
                    suffixIcon: _sc.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: AppColors.textLight),
                            onPressed: () {
                              _sc.clear();
                              dp.search('');
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FC(
                        dp.selectedSpecialty == 'All'
                            ? 'Specialty'
                            : dp.selectedSpecialty,
                        Icons.medical_services_outlined,
                        false,
                        () => _filter(context, dp, true),
                      ),
                      const SizedBox(width: 8),
                      _FC(
                        dp.selectedCity == 'All Cities'
                            ? 'City'
                            : dp.selectedCity,
                        Icons.location_city_outlined,
                        false,
                        () => _filter(context, dp, false),
                      ),
                      const SizedBox(width: 8),
                      _FC(
                        dp.availableOnly ? 'Available ✓' : 'Available',
                        Icons.circle,
                        dp.availableOnly,
                        () => dp.toggleAvailableOnly(!dp.availableOnly),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: dp.isLoading
          ? const Center(child: CircularProgressIndicator())
          : dp.filtered.isEmpty
              ? EmptyState(
                  Icons.person_search_rounded,
                  dp.doctors.isEmpty
                      ? 'No doctors registered yet'
                      : 'No doctors found',
                  dp.doctors.isEmpty
                      ? 'Doctors appear once they complete their profile'
                      : 'Try adjusting filters',
                )
              : RefreshIndicator(
                  onRefresh: dp.loadDoctors,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: dp.filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => DoctorCard(doctor: dp.filtered[i]),
                  ),
                ),
    );
  }

  void _filter(BuildContext ctx, DoctorProvider dp, bool isSpec) {
    final opts = isSpec ? AppData.specialties : AppData.cities;
    final sel = isSpec ? dp.selectedSpecialty : dp.selectedCity;
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isSpec ? 'Select Specialty' : 'Select City',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: opts
                    .map((o) => ListTile(
                          title: Text(
                            o,
                            style: TextStyle(
                              fontWeight:
                                  sel == o ? FontWeight.w700 : FontWeight.w500,
                              color: sel == o
                                  ? AppColors.primary
                                  : AppColors.textDark,
                            ),
                          ),
                          trailing: sel == o
                              ? const Icon(Icons.check_rounded,
                                  color: AppColors.primary)
                              : null,
                          onTap: () {
                            if (isSpec) {
                              dp.filterSpecialty(o);
                            } else {
                              dp.filterCity(o);
                            }
                            Navigator.pop(ctx);
                          },
                          tileColor: sel == o
                              ? AppColors.primary.withOpacity(0.05)
                              : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FC extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  const _FC(this.label, this.icon, this.isActive, this.onTap);

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive
                  ? AppColors.primary
                  : AppColors.textLight.withOpacity(0.4),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isActive ? Colors.white : AppColors.textMid,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : AppColors.textMid,
                ),
              ),
            ],
          ),
        ),
      );
}
