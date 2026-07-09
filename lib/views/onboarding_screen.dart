import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OBState();
}

class _OBState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _page = 0;
  final _pages = const [
    _OBD(
        Icons.search_rounded,
        'Find Top Doctors',
        'Browse verified specialists across Pakistan — by specialty, city, and availability.',
        AppColors.primary),
    _OBD(
        Icons.calendar_today_rounded,
        'Easy Booking',
        'Book appointments in seconds. Pick your time slot and get real-time confirmation.',
        AppColors.secondary),
    _OBD(
        Icons.map_rounded,
        'Doctors Near You',
        'View doctors on an interactive Pakistan map. Healthcare is always close.',
        Color(0xFF7C3AED)),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: TextButton(
                    onPressed: _goLogin,
                    child: const Text('Skip',
                        style: TextStyle(
                            color: AppColors.textMid,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _ctrl,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemCount: _pages.length,
                  itemBuilder: (_, i) => _OBPage(data: _pages[i]),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _page == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _page == i
                                ? AppColors.primary
                                : AppColors.textLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_page < _pages.length - 1) {
                            _ctrl.nextPage(
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeInOut);
                          } else {
                            _goLogin();
                          }
                        },
                        child: Text(
                            _page < _pages.length - 1 ? 'Next' : 'Get Started'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  void _goLogin() => Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (_) => const LoginScreen()));
}

class _OBD {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  const _OBD(this.icon, this.title, this.subtitle, this.color);
}

class _OBPage extends StatelessWidget {
  final _OBD data;
  const _OBPage({required this.data});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                  color: data.color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(data.icon, color: data.color, size: 72),
            ),
            const SizedBox(height: 40),
            Text(
              data.title,
              style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              data.subtitle,
              style: const TextStyle(
                  fontSize: 15, color: AppColors.textMid, height: 1.6),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
}
