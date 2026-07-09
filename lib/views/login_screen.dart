import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/doctor_models.dart';
import '../models/user_models.dart';
import '../providers/auth_provider.dart';
import '../providers/doctor_provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/admin_provider.dart';
import '../constants/app_colors.dart';
import '../services/supabase_service.dart';
import '../utils/helpers.dart';
import 'signup_screen.dart';
import 'patient/patient_main_screen.dart';
import 'doctor/doctor_main_screen.dart';
import 'admin/admin_main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  bool _obs = true;
  final _fk = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _fk,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.favorite_rounded,
                          color: AppColors.primary, size: 28),
                    ),
                    const SizedBox(width: 10),
                    const Text('PulsePoint',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark)),
                  ],
                ),
                const SizedBox(height: 40),
                const Text('Welcome Back 👋',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark)),
                const SizedBox(height: 8),
                const Text('Sign in to your account',
                    style: TextStyle(fontSize: 15, color: AppColors.textMid)),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _emailC,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                  decoration: const InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'doctor@example.com',
                      prefixIcon: Icon(Icons.email_outlined,
                          color: AppColors.textLight)),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passC,
                  obscureText: _obs,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Minimum 6 characters'
                      : null,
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
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _forgotPassword(context),
                    child: const Text('Forgot Password?',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                if (auth.error != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.error.withOpacity(0.3))),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.error, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(auth.error!,
                                style: const TextStyle(
                                    color: AppColors.error,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500))),
                        GestureDetector(
                            onTap: auth.clearError,
                            child: const Icon(Icons.close,
                                color: AppColors.error, size: 16)),
                      ],
                    ),
                  ),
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
                        : const Text('Sign In'),
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Don\'t have an account? ',
                        style: TextStyle(color: AppColors.textMid)),
                    TextButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SignUpScreen())),
                      child: const Text('Sign Up',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_fk.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_emailC.text.trim(), _passC.text.trim());
    if (ok && mounted) _navByRole(context, auth.role!);
  }

  void _forgotPassword(BuildContext ctx) {
    final emailC = TextEditingController(text: _emailC.text);
    showDialog(
        context: ctx,
        builder: (_) => AlertDialog(
              title: const Text('Reset Password',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Enter your email to receive a reset link.',
                      style: TextStyle(color: AppColors.textMid)),
                  const SizedBox(height: 16),
                  TextField(
                      controller: emailC,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined))),
                ],
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await context
                          .read<AuthProvider>()
                          .sendPasswordReset(emailC.text.trim());
                      if (ctx.mounted)
                        showSnack(ctx, 'Reset link sent! Check your inbox ✉️',
                            AppColors.success);
                    },
                    child: const Text('Send Link')),
              ],
            ));
  }

  Future<void> _navByRole(BuildContext ctx, UserRole role) async {
    final dp = ctx.read<DoctorProvider>();
    final ap = ctx.read<AppointmentProvider>();
    final np = ctx.read<NotificationProvider>();
    final auth = ctx.read<AuthProvider>();
    np.load(auth.currentUser!.id);
    switch (role) {
      case UserRole.patient:
        dp.loadDoctors();
        ap.loadPatientAppointments(auth.currentUser!.id);
        if (ctx.mounted)
          Navigator.pushReplacement(ctx,
              MaterialPageRoute(builder: (_) => const PatientMainScreen()));
        break;
      case UserRole.doctor:
        await dp.loadDoctors();
        DoctorProfile? doc = dp.getDoctorByUserId(auth.currentUser!.id);
        doc ??= await DB.getDoctorByUserId(auth.currentUser!.id);
        if (doc != null && doc.id.isNotEmpty) {
          await ap.loadDoctorAppointments(doc.id);
        }
        if (ctx.mounted)
          Navigator.pushReplacement(
              ctx, MaterialPageRoute(builder: (_) => const DoctorMainScreen()));
        break;
      case UserRole.admin:
        dp.loadDoctors();
        dp.loadAdminDoctors();
        ap.loadAllAppointments();
        ctx.read<AdminProvider>().loadStats();
        if (ctx.mounted)
          Navigator.pushReplacement(
              ctx, MaterialPageRoute(builder: (_) => const AdminMainScreen()));
        break;
    }
  }
}
