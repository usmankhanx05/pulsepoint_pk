import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_models.dart';
import '../providers/auth_provider.dart';
import '../providers/doctor_provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/admin_provider.dart';
import '../constants/app_colors.dart';
import '../utils/helpers.dart';
import 'patient/patient_main_screen.dart';
import 'doctor/doctor_main_screen.dart';
import 'admin/admin_main_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpState();
}

class _SignUpState extends State<SignUpScreen> {
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();
  final _passC = TextEditingController();
  UserRole _role = UserRole.patient;
  bool _obs = true;
  final _fk = GlobalKey<FormState>();

  @override
  void dispose() {
    for (final c in [_nameC, _emailC, _phoneC, _passC]) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _fk,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Join PulsePoint 🏥',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark)),
              const SizedBox(height: 8),
              const Text('Create your free account to get started',
                  style: TextStyle(fontSize: 14, color: AppColors.textMid)),
              const SizedBox(height: 28),
              const Text('I am a:',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                      fontSize: 14)),
              const SizedBox(height: 12),
              Row(
                children: UserRole.values.map((r) {
                  final sel = _role == r;
                  final col = r == UserRole.patient
                      ? AppColors.primary
                      : r == UserRole.doctor
                          ? AppColors.doctorPrimary
                          : AppColors.adminPrimary;
                  final label = r.name[0].toUpperCase() + r.name.substring(1);
                  return Expanded(
                    child: Padding(
                      padding:
                          EdgeInsets.only(right: r != UserRole.admin ? 8 : 0),
                      child: GestureDetector(
                        onTap: () => setState(() => _role = r),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                              color: sel ? col : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: sel
                                      ? col
                                      : AppColors.textLight.withOpacity(0.4),
                                  width: 1.5)),
                          child: Center(
                              child: Text(label,
                                  style: TextStyle(
                                      color: sel
                                          ? Colors.white
                                          : AppColors.textMid,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13))),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              _field('Full Name', _nameC, Icons.person_outline),
              const SizedBox(height: 14),
              _field('Email Address', _emailC, Icons.email_outlined,
                  type: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter valid email'
                      : null),
              const SizedBox(height: 14),
              _field('Phone Number', _phoneC, Icons.phone_outlined,
                  type: TextInputType.phone),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passC,
                obscureText: _obs,
                validator: (v) =>
                    (v == null || v.length < 6) ? 'Min 6 characters' : null,
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: '••••••••',
                  prefixIcon: const Icon(Icons.lock_outline_rounded,
                      color: AppColors.textLight),
                  suffixIcon: IconButton(
                    icon: Icon(
                        _obs
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.textLight),
                    onPressed: () => setState(() => _obs = !_obs),
                  ),
                ),
              ),
              if (auth.error != null)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: AppColors.error.withOpacity(0.3))),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.error, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(auth.error!,
                              style: const TextStyle(
                                  color: AppColors.error, fontSize: 13))),
                    ],
                  ),
                ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: auth.isLoading ? null : _submit,
                  child: auth.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Create Account'),
                ),
              ),
              if (_role == UserRole.doctor)
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppColors.doctorPrimary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          color: AppColors.doctorPrimary, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                          child: Text(
                        'You\'ll complete your professional profile after signup.',
                        style: TextStyle(
                            color: AppColors.doctorPrimary, fontSize: 12),
                      )),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController c, IconData icon,
      {TextInputType type = TextInputType.text,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: c,
      keyboardType: type,
      validator: validator ??
          (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
      decoration: InputDecoration(
          labelText: label, prefixIcon: Icon(icon, color: AppColors.textLight)),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_fk.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signUp(
        _nameC.text, _emailC.text, _phoneC.text, _passC.text, _role);
    if (ok && mounted) {
      final dp = context.read<DoctorProvider>();
      final ap = context.read<AppointmentProvider>();
      final np = context.read<NotificationProvider>();
      dp.loadDoctors();
      np.load(auth.currentUser!.id);
      Widget home;
      switch (_role) {
        case UserRole.patient:
          ap.loadPatientAppointments(auth.currentUser!.id);
          home = const PatientMainScreen();
          break;
        case UserRole.doctor:
          home = const DoctorMainScreen();
          break;
        case UserRole.admin:
          ap.loadAllAppointments();
          dp.loadAdminDoctors();
          context.read<AdminProvider>().loadStats();
          home = const AdminMainScreen();
          break;
      }
      Navigator.pushAndRemoveUntil(
          context, MaterialPageRoute(builder: (_) => home), (_) => false);
    }
  }
}
