import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/doctor_models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../services/supabase_service.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_data.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import '../doctor_detail_screen.dart';

class DoctorProfileScreen extends StatefulWidget {
  const DoctorProfileScreen({super.key});

  @override
  State<DoctorProfileScreen> createState() => _DocProfileState();
}

class _DocProfileState extends State<DoctorProfileScreen> {
  final _fk = GlobalKey<FormState>();
  bool _avail = true, _saving = false, _loaded = false;
  List<String> _selDays = [];
  File? _localAvatar;
  bool _uploadingAvatar = false;

  late final TextEditingController _nC,
      _spC,
      _quC,
      _hoC,
      _clC,
      _adC,
      _phC,
      _liC,
      _exC,
      _feC,
      _abC,
      _ciC;

  @override
  void initState() {
    super.initState();
    _nC = TextEditingController();
    _spC = TextEditingController();
    _quC = TextEditingController();
    _hoC = TextEditingController();
    _clC = TextEditingController();
    _adC = TextEditingController();
    _phC = TextEditingController();
    _liC = TextEditingController();
    _exC = TextEditingController();
    _feC = TextEditingController();
    _abC = TextEditingController();
    _ciC = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    final dp = context.read<DoctorProvider>();
    DoctorProfile? doc = dp.getDoctorByUserId(auth.currentUser?.id ?? '');
    doc ??= await DB.getDoctorByUserId(auth.currentUser?.id ?? '');
    if (doc != null) {
      _nC.text = doc.name;
      _spC.text = doc.specialty;
      _quC.text = doc.qualification;
      _hoC.text = doc.hospital;
      _clC.text = doc.clinicName;
      _adC.text = doc.clinicAddress;
      _phC.text = doc.phone;
      _liC.text = doc.licenseNo;
      _exC.text = doc.experience > 0 ? '${doc.experience}' : '';
      _feC.text = doc.fee > 0 ? '${doc.fee}' : '';
      _abC.text = doc.about;
      _ciC.text = doc.city;
      _avail = doc.available;
      _selDays = List.from(doc.availableDays);
    } else {
      final u = auth.currentUser;
      _nC.text = u?.name ?? '';
      _phC.text = u?.phone ?? '';
      _ciC.text = u?.city ?? '';
      _selDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    }
    if (mounted) setState(() => _loaded = true);
  }

  @override
  void dispose() {
    for (final c in [
      _nC,
      _spC,
      _quC,
      _hoC,
      _clC,
      _adC,
      _phC,
      _liC,
      _exC,
      _feC,
      _abC,
      _ciC
    ]) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final dp = context.watch<DoctorProvider>();
    final doc = dp.getDoctorByUserId(auth.currentUser?.id ?? '');
    if (!_loaded)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Doctor Profile'),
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
      body: Form(
        key: _fk,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.doctorPrimary, width: 2),
                      ),
                      child: _uploadingAvatar
                          ? const CircleAvatar(
                              backgroundColor: AppColors.background,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : _localAvatar != null
                              ? ClipOval(
                                  child: Image.file(_localAvatar!,
                                      fit: BoxFit.cover))
                              : Avatar(
                                  url: doc?.photoUrl,
                                  name: _nC.text.isNotEmpty ? _nC.text : 'D',
                                  size: 100,
                                  color: AppColors.doctorPrimary),
                    ),
                    GestureDetector(
                      onTap: () => showImagePicker(context, _handleAvatar),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                            color: AppColors.doctorPrimary,
                            shape: BoxShape.circle),
                        child: const Icon(Icons.camera_alt_rounded,
                            color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Center(
                  child: Text('Tap to update photo',
                      style:
                          TextStyle(color: AppColors.textLight, fontSize: 12))),
              const SizedBox(height: 20),

              _completion(),
              const SizedBox(height: 20),

              _pSec(
                  '👤 Personal',
                  Column(children: [
                    _pF('Full Name', _nC, Icons.person_outline, req: true),
                    _pF('Specialty', _spC, Icons.medical_services_outlined,
                        req: true, hint: 'e.g. Cardiologist'),
                    _pF('Qualification', _quC, Icons.school_outlined,
                        req: true, hint: 'e.g. MBBS, FCPS'),
                    _pF('Phone', _phC, Icons.phone_outlined,
                        type: TextInputType.phone, req: true),
                    _pF('City', _ciC, Icons.location_city_outlined, req: true),
                    _pF('Years of Experience', _exC,
                        Icons.work_history_outlined,
                        type: TextInputType.number),
                  ])),
              const SizedBox(height: 16),

              _pSec(
                  '🏥 Clinic & Hospital',
                  Column(children: [
                    _pF('Hospital', _hoC, Icons.account_balance_outlined),
                    _pF('Clinic Name', _clC, Icons.local_hospital_outlined),
                    _pF('Clinic Address', _adC, Icons.location_on_outlined,
                        maxLines: 2),
                    _pF('PMDC License No.', _liC, Icons.badge_outlined,
                        req: true),
                    _pF('Consultation Fee (PKR)', _feC, Icons.payments_outlined,
                        type: TextInputType.number, req: true),
                  ])),
              const SizedBox(height: 16),

              _pSec(
                  '📝 About',
                  _pF('Professional bio, specializations, achievements...',
                      _abC, Icons.info_outline_rounded,
                      maxLines: 5)),
              const SizedBox(height: 16),

              _pSec(
                  '📅 Availability',
                  Column(children: [
                    Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            const Text('Available for Appointments',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                    fontSize: 14)),
                            Text(
                                _avail
                                    ? 'Patients can book appointments'
                                    : 'Hidden from patient search',
                                style: TextStyle(
                                    color: _avail
                                        ? AppColors.success
                                        : AppColors.error,
                                    fontSize: 12)),
                          ])),
                      Switch(
                          value: _avail,
                          onChanged: (v) => setState(() => _avail = v),
                          activeColor: AppColors.doctorPrimary),
                    ]),
                    const SizedBox(height: 16),
                    const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Available Days',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: AppColors.textDark))),
                    const SizedBox(height: 10),
                    Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppData.allDays.map((d) {
                          final sel = _selDays.contains(d);
                          return GestureDetector(
                            onTap: () => setState(() {
                              if (sel)
                                _selDays.remove(d);
                              else
                                _selDays.add(d);
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: sel
                                    ? AppColors.doctorPrimary
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: sel
                                        ? AppColors.doctorPrimary
                                        : AppColors.textLight.withOpacity(0.4)),
                              ),
                              child: Text(d,
                                  style: TextStyle(
                                      color: sel
                                          ? Colors.white
                                          : AppColors.textMid,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                            ),
                          );
                        }).toList()),
                  ])),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.doctorPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Save Profile',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _preview,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.doctorPrimary,
                      side: const BorderSide(color: AppColors.doctorPrimary),
                      padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: const Text('Preview Public Profile',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _completion() {
    final fs = [
      _nC.text,
      _spC.text,
      _quC.text,
      _phC.text,
      _liC.text,
      _feC.text,
      _abC.text
    ];
    final filled = fs.where((f) => f.isNotEmpty).length;
    final pct = filled / fs.length;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Row(children: [
          const Text('Profile Completion',
              style: TextStyle(
                  fontWeight: FontWeight.w700, color: AppColors.textDark)),
          const Spacer(),
          Text('${(pct * 100).round()}%',
              style: TextStyle(
                  color: pct == 1 ? AppColors.success : AppColors.warning,
                  fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation(
                pct == 1 ? AppColors.success : AppColors.doctorPrimary),
            minHeight: 8,
          ),
        ),
        if (pct < 1) ...[
          const SizedBox(height: 6),
          const Text('Complete your profile to appear in patient search',
              style: TextStyle(color: AppColors.textLight, fontSize: 11)),
        ],
      ]),
    );
  }

  Widget _pF(String label, TextEditingController c, IconData icon,
          {TextInputType type = TextInputType.text,
          int maxLines = 1,
          bool req = false,
          String? hint}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: c,
          keyboardType: type,
          maxLines: maxLines,
          onChanged: (_) => setState(() {}),
          validator: req
              ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
              : null,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.textLight, size: 20),
            suffixIcon: c.text.isNotEmpty
                ? const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 18)
                : null,
          ),
        ),
      );

  Widget _pSec(String title, Widget child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.03), blurRadius: 10)
                ]),
            child: child,
          ),
        ],
      );

  Future<void> _handleAvatar(File file) async {
    setState(() {
      _localAvatar = file;
      _uploadingAvatar = true;
    });
    final url = await context.read<AuthProvider>().uploadAndSaveAvatar(file);
    if (url != null) {
      final auth = context.read<AuthProvider>();
      try {
        await DB.saveDoctorProfile(auth.currentUser!.id, {'photo_url': url});
      } catch (_) {}
    }
    setState(() => _uploadingAvatar = false);
    if (mounted)
      showSnack(
          context,
          url != null
              ? 'Photo updated ✓'
              : 'Upload failed — check Storage bucket config',
          url != null ? AppColors.success : AppColors.error);
  }

  Future<void> _save() async {
    if (!_fk.currentState!.validate()) {
      showSnack(
          context, 'Please fill in all required fields', AppColors.warning);
      return;
    }
    setState(() => _saving = true);
    final auth = context.read<AuthProvider>();
    final dp = context.read<DoctorProvider>();
    final Map<String, dynamic> data = {
      'name': _nC.text.trim(),
      'specialty': _spC.text.trim(),
      'qualification': _quC.text.trim(),
      'hospital': _hoC.text.trim(),
      'clinic_name': _clC.text.trim(),
      'clinic_address': _adC.text.trim(),
      'phone': _phC.text.trim(),
      'license_no': _liC.text.trim(),
      'experience': int.tryParse(_exC.text.trim()) ?? 0,
      'fee': int.tryParse(_feC.text.trim()) ?? 0,
      'about': _abC.text.trim(),
      'city': _ciC.text.trim(),
      'available': _avail,
      'available_days': _selDays,
    };
    final existingDoc = dp.getDoctorByUserId(auth.currentUser!.id);
    if (existingDoc?.photoUrl != null && existingDoc!.photoUrl!.isNotEmpty) {
      data['photo_url'] = existingDoc.photoUrl;
    }
    debugPrint('Saving doctor profile: userId=${auth.currentUser!.id}');
    try {
      await dp.saveDoctorProfile(auth.currentUser!.id, data);
      await auth.updateProfile(
          _nC.text.trim(), _phC.text.trim(), _ciC.text.trim());
      if (mounted) showSnack(context, '✓ Profile saved!', AppColors.success);
    } catch (e) {
      debugPrint('DoctorProfile _save error: $e');
      if (mounted) {
        final msg = e
            .toString()
            .replaceAll('Exception:', '')
            .replaceAll('PostgrestException', 'DB error')
            .replaceAll('(statusCode: 4', '(')
            .trim();
        showSnack(context, 'Save failed: $msg', AppColors.error);
      }
    }
    setState(() => _saving = false);
  }

  void _preview() {
    final dp = context.read<DoctorProvider>();
    final auth = context.read<AuthProvider>();
    final doc = dp.getDoctorByUserId(auth.currentUser?.id ?? '');
    if (doc != null) {
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doc)));
    } else {
      showSnack(
          context, 'Save your profile first to preview it', AppColors.warning);
    }
  }
}
