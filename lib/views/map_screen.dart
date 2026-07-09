import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/doctor_provider.dart';
import '../constants/app_colors.dart';
import '../models/doctor_models.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';
import 'doctor_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapState();
}

class _MapState extends State<MapScreen> {
  final MapController _mc = MapController();
  DoctorProfile? _sel;
  LatLng? _userLocation;
  bool _locating = false;
  String _specFilter = 'All';
  bool _availableOnly = false;
  bool _showNearby = false;
  final _searchC = TextEditingController();
  String _searchQ = '';

  static const _pkCenter = LatLng(30.3753, 69.3451);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryGetLocation());
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  Future<void> _tryGetLocation() async {
    setState(() => _locating = true);
    try {
      final pos = await _getPosition();
      if (pos != null && mounted) {
        setState(() {
          _userLocation = LatLng(pos.$1, pos.$2);
          _locating = false;
        });
        _mc.move(_userLocation!, 10.0);
      } else {
        setState(() => _locating = false);
      }
    } catch (_) {
      setState(() => _locating = false);
    }
  }

  Future<(double, double)?> _getPosition() async {
    // Placeholder – integrate geolocator if needed. Returns null to fallback to Pakistan center.
    return null;
  }

  double _distanceBetween(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  double _toRad(double deg) => deg * 3.141592653589793 / 180;

  String _distanceLabel(DoctorProfile doc) {
    if (_userLocation == null)
      return doc.city.isNotEmpty ? doc.city : 'Pakistan';
    final km = _distanceBetween(
        _userLocation!.latitude, _userLocation!.longitude, doc.lat, doc.lng);
    if (km < 1) return '${(km * 1000).round()} m away';
    return '${km.toStringAsFixed(1)} km away';
  }

  List<DoctorProfile> _filtered(List<DoctorProfile> all) {
    final q = _searchQ.toLowerCase();
    List<DoctorProfile> list = all.where((d) {
      final mQ = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q) ||
          d.city.toLowerCase().contains(q);
      final mS = _specFilter == 'All' || d.specialty == _specFilter;
      final mA = !_availableOnly || d.available;
      return mQ && mS && mA;
    }).toList();

    if (_showNearby && _userLocation != null) {
      list.sort((a, b) {
        final dA = _distanceBetween(
            _userLocation!.latitude, _userLocation!.longitude, a.lat, a.lng);
        final dB = _distanceBetween(
            _userLocation!.latitude, _userLocation!.longitude, b.lat, b.lng);
        return dA.compareTo(dB);
      });
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final dp = context.watch<DoctorProvider>();
    final doctors = _filtered(dp.doctors);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Doctors Near You'),
        backgroundColor: Colors.white,
        actions: [
          if (_locating)
            const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.primary)))
          else
            IconButton(
              icon: Icon(Icons.my_location_rounded,
                  color: _userLocation != null
                      ? AppColors.primary
                      : AppColors.textMid),
              tooltip: 'My Location',
              onPressed: _tryGetLocation,
            ),
          IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: dp.loadDoctors),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mc,
            options: const MapOptions(
              initialCenter: _pkCenter,
              initialZoom: 5.5,
              minZoom: 4,
              maxZoom: 18,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'pk.pulsepoint',
              ),
              if (_userLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _userLocation!,
                      width: 48,
                      height: 48,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.primary, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.primary.withOpacity(0.4),
                                blurRadius: 12,
                                spreadRadius: 2)
                          ],
                        ),
                        child: const Icon(Icons.person_pin_circle_rounded,
                            color: AppColors.primary, size: 28),
                      ),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: doctors.map((doc) {
                  final isSel = _sel?.id == doc.id;
                  final color = isSel
                      ? AppColors.accent
                      : (doc.available
                          ? AppColors.primary
                          : AppColors.textLight);
                  return Marker(
                    point: LatLng(doc.lat, doc.lng),
                    width: isSel ? 52 : 44,
                    height: isSel ? 52 : 44,
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _sel = isSel ? null : doc);
                        if (!isSel) _mc.move(LatLng(doc.lat, doc.lng), 12.0);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white, width: isSel ? 3 : 2),
                          boxShadow: [
                            BoxShadow(
                                color: color.withOpacity(0.4),
                                blurRadius: isSel ? 14 : 8,
                                offset: const Offset(0, 3))
                          ],
                        ),
                        child: Icon(Icons.medical_services_rounded,
                            color: Colors.white, size: isSel ? 26 : 20),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          Positioned(
            top: 10,
            left: 12,
            right: 12,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 3))
                      ]),
                  child: TextField(
                    controller: _searchC,
                    onChanged: (q) => setState(() {
                      _searchQ = q;
                      _sel = null;
                    }),
                    decoration: InputDecoration(
                      hintText: 'Search doctor, specialty, city...',
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.primary, size: 22),
                      suffixIcon: _searchQ.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear,
                                  color: AppColors.textLight, size: 18),
                              onPressed: () {
                                _searchC.clear();
                                setState(() {
                                  _searchQ = '';
                                  _sel = null;
                                });
                              })
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _MapChip(
                        label:
                            _userLocation != null ? 'Nearest First' : 'Nearby',
                        icon: Icons.near_me_rounded,
                        active: _showNearby,
                        color: AppColors.secondary,
                        onTap: () {
                          if (_userLocation == null) {
                            _tryGetLocation();
                            showSnack(context, 'Getting your location...',
                                AppColors.primary);
                          } else {
                            setState(() {
                              _showNearby = !_showNearby;
                              _sel = null;
                            });
                          }
                        },
                      ),
                      const SizedBox(width: 8),
                      _MapChip(
                        label: 'Available',
                        icon: Icons.check_circle_outline_rounded,
                        active: _availableOnly,
                        color: AppColors.success,
                        onTap: () => setState(() {
                          _availableOnly = !_availableOnly;
                          _sel = null;
                        }),
                      ),
                      const SizedBox(width: 8),
                      ...[
                        'All',
                        'Cardiologist',
                        'Neurologist',
                        'Dermatologist',
                        'Pediatrician',
                        'Gynecologist',
                        'General Physician',
                        'Psychiatrist',
                        'Orthopedic Surgeon'
                      ].map((s) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _MapChip(
                              label: s == 'All' ? 'All Specialties' : s,
                              icon: null,
                              active: _specFilter == s,
                              color: AppColors.primary,
                              onTap: () => setState(() {
                                _specFilter = s;
                                _sel = null;
                              }),
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 110,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8)
                  ]),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.medical_services_rounded,
                      color: Colors.white, size: 14),
                  const SizedBox(width: 6),
                  Text(
                      '${doctors.length} doctor${doctors.length == 1 ? '' : 's'} found',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          Positioned(
            top: 110,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.08), blurRadius: 10)
                  ]),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LegRow(AppColors.primary, 'Available'),
                  const SizedBox(height: 4),
                  _LegRow(AppColors.textLight, 'Unavailable'),
                  if (_userLocation != null) ...[
                    const SizedBox(height: 4),
                    _LegRow(Colors.blue, 'You'),
                  ],
                ],
              ),
            ),
          ),
          if (dp.isLoading)
            const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(
                    color: AppColors.primary,
                    backgroundColor: Colors.transparent)),
          if (_sel != null)
            Positioned(
              bottom: 20,
              left: 12,
              right: 12,
              child: _MapCard(
                doctor: _sel!,
                distanceLabel: _distanceLabel(_sel!),
                onClose: () => setState(() => _sel = null),
              ),
            ),
          if (_sel == null && doctors.isNotEmpty && _showNearby)
            Positioned(
              bottom: 20,
              left: 12,
              right: 12,
              child: Container(
                height: 130,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.1), blurRadius: 20)
                    ]),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                      child: Row(
                        children: [
                          const Icon(Icons.near_me_rounded,
                              color: AppColors.secondary, size: 16),
                          const SizedBox(width: 6),
                          const Text('Nearest Doctors',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppColors.textDark)),
                          const Spacer(),
                          Text('${doctors.length} found',
                              style: const TextStyle(
                                  color: AppColors.textMid, fontSize: 11)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                        itemCount: doctors.length > 6 ? 6 : doctors.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final doc = doctors[i];
                          return GestureDetector(
                            onTap: () {
                              setState(() => _sel = doc);
                              _mc.move(LatLng(doc.lat, doc.lng), 13.0);
                            },
                            child: Container(
                              width: 130,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(12)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Avatar(
                                          url: doc.photoUrl,
                                          name: doc.name,
                                          size: 32,
                                          color: AppColors.primary),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(doc.name.split(' ').last,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 11,
                                                    color: AppColors.textDark),
                                                overflow:
                                                    TextOverflow.ellipsis),
                                            Text(
                                                doc.specialty.isNotEmpty
                                                    ? doc.specialty
                                                        .split(' ')
                                                        .first
                                                    : 'Doctor',
                                                style: const TextStyle(
                                                    color: AppColors.primary,
                                                    fontSize: 10)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(_distanceLabel(doc),
                                      style: const TextStyle(
                                          color: AppColors.secondary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600)),
                                  Text('PKR ${doc.fee > 0 ? doc.fee : "Free"}',
                                      style: const TextStyle(
                                          color: AppColors.textMid,
                                          fontSize: 10)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool active;
  final Color color;
  final VoidCallback onTap;
  const _MapChip(
      {required this.label,
      this.icon,
      required this.active,
      required this.color,
      required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: active ? color : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: active ? color : AppColors.textLight.withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: active ? Colors.white : color),
                const SizedBox(width: 5)
              ],
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : AppColors.textMid)),
            ],
          ),
        ),
      );
}

class _LegRow extends StatelessWidget {
  final Color color;
  final String label;
  const _LegRow(this.color, this.label);
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(fontSize: 10, color: AppColors.textMid)),
        ],
      );
}

class _MapCard extends StatelessWidget {
  final DoctorProfile doctor;
  final String distanceLabel;
  final VoidCallback onClose;
  const _MapCard(
      {required this.doctor,
      required this.distanceLabel,
      required this.onClose});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 24,
                offset: const Offset(0, 6))
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Avatar(
                        url: doctor.photoUrl,
                        name: doctor.name,
                        size: 62,
                        color: AppColors.primary),
                    if (doctor.available)
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2)),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: Text(doctor.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: AppColors.textDark))),
                          if (doctor.isVerified)
                            const Icon(Icons.verified_rounded,
                                color: AppColors.primary, size: 16),
                          const SizedBox(width: 4),
                          GestureDetector(
                              onTap: onClose,
                              child: const Icon(Icons.close,
                                  color: AppColors.textLight, size: 18)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                          doctor.specialty.isNotEmpty
                              ? doctor.specialty
                              : 'Doctor',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(Icons.near_me_rounded,
                              size: 12, color: AppColors.secondary),
                          const SizedBox(width: 4),
                          Text(distanceLabel,
                              style: const TextStyle(
                                  color: AppColors.secondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Color(0xFFFBBF24), size: 13),
                          Text(
                              ' ${doctor.rating > 0 ? doctor.rating.toStringAsFixed(1) : 'New'}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMid,
                                  fontWeight: FontWeight.w600)),
                          const Text(' · ',
                              style: TextStyle(color: AppColors.textLight)),
                          Text(doctor.fee > 0 ? 'PKR ${doctor.fee}' : 'Free',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textMid)),
                          if (doctor.timeSlots.isNotEmpty) ...[
                            const Text(' · ',
                                style: TextStyle(color: AppColors.textLight)),
                            Text('${doctor.timeSlots.length} slots',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.textMid)),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                DoctorDetailScreen(doctor: doctor))),
                    icon: const Icon(Icons.info_outline_rounded, size: 16),
                    label: const Text('View Profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: doctor.available && doctor.timeSlots.isNotEmpty
                        ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    DoctorDetailScreen(doctor: doctor)))
                        : null,
                    icon: const Icon(Icons.calendar_today_rounded, size: 16),
                    label: Text(doctor.available ? 'Book Now' : 'Unavailable'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: doctor.available
                          ? AppColors.primary
                          : AppColors.textLight,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}
