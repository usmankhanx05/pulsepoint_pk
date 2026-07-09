import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/doctor_models.dart';
import '../models/user_models.dart';
import '../services/supabase_service.dart';
import '../providers/auth_provider.dart';
import '../providers/appointment_provider.dart';
import '../constants/app_colors.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';
import 'booking_success_screen.dart';

class DoctorDetailScreen extends StatefulWidget {
  final DoctorProfile doctor;
  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailScreen> createState() => _DocDetailState();
}

class _DocDetailState extends State<DoctorDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  List<DoctorReview> _reviews = [];
  bool _loadingReviews = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      _reviews = await DB.getReviews(widget.doctor.id);
    } catch (_) {}
    if (mounted) setState(() => _loadingReviews = false);
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doctor;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, Color(0xFF00C2A8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: Avatar(
                                url: doc.photoUrl,
                                name: doc.name,
                                size: 90,
                                color: Colors.white),
                          ),
                          if (doc.isVerified)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.verified_rounded,
                                  color: Colors.white, size: 14),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(doc.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800)),
                      Text(doc.specialty.isNotEmpty ? doc.specialty : 'Doctor',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _IB(
                              Icons.star_rounded,
                              doc.rating > 0
                                  ? '${doc.rating.toStringAsFixed(1)}'
                                  : 'New',
                              const Color(0xFFFBBF24)),
                          const SizedBox(width: 16),
                          _IB(
                              Icons.work_outline_rounded,
                              doc.experience > 0
                                  ? '${doc.experience} yrs'
                                  : 'New',
                              Colors.white70),
                          const SizedBox(width: 16),
                          _IB(Icons.people_outline_rounded,
                              '${doc.reviewCount} reviews', Colors.white70),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tab,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textMid,
                    indicatorColor: AppColors.primary,
                    labelStyle: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13),
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'Reviews'),
                      Tab(text: 'Book')
                    ],
                  ),
                ),
                SizedBox(
                  height: 600,
                  child: TabBarView(
                    controller: _tab,
                    children: [
                      _DocOverview(doc: doc),
                      _DocReviews(
                          reviews: _reviews,
                          loading: _loadingReviews,
                          doctor: doc,
                          onReviewAdded: _loadReviews),
                      _BookTab(doctor: doc),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IB extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _IB(this.icon, this.text, this.color);
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 3),
          Text(text,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      );
}

class _DocOverview extends StatelessWidget {
  final DoctorProfile doc;
  const _DocOverview({required this.doc});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DS(
                'About',
                Text(
                  doc.about.isNotEmpty
                      ? doc.about
                      : 'This doctor has not added a bio yet.',
                  style: const TextStyle(
                      color: AppColors.textMid, height: 1.7, fontSize: 14),
                )),
            const SizedBox(height: 20),
            _DS(
                'Clinic Information',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (doc.clinicName.isNotEmpty) ...[
                      _IR(Icons.local_hospital_outlined, doc.clinicName),
                      const SizedBox(height: 8)
                    ],
                    if (doc.clinicAddress.isNotEmpty) ...[
                      _IR(Icons.location_on_outlined, doc.clinicAddress),
                      const SizedBox(height: 8)
                    ],
                    if (doc.phone.isNotEmpty) ...[
                      _IR(Icons.phone_outlined, doc.phone),
                      const SizedBox(height: 8)
                    ],
                    if (doc.licenseNo.isNotEmpty) ...[
                      _IR(Icons.badge_outlined, 'PMDC: ${doc.licenseNo}'),
                      const SizedBox(height: 8)
                    ],
                    if (doc.qualification.isNotEmpty)
                      _IR(Icons.school_outlined, doc.qualification),
                  ],
                )),
            if (doc.availableDays.isNotEmpty) ...[
              const SizedBox(height: 20),
              _DS(
                  'Available Days',
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: doc.availableDays
                        .map((d) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8)),
                              child: Text(d,
                                  style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12)),
                            ))
                        .toList(),
                  )),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: AppColors.success.withOpacity(0.2))),
              child: Row(
                children: [
                  const Icon(Icons.payments_outlined,
                      color: AppColors.success, size: 28),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Consultation Fee',
                          style: TextStyle(
                              color: AppColors.textMid, fontSize: 12)),
                      Text(doc.fee > 0 ? 'PKR ${doc.fee}' : 'Fee not set',
                          style: const TextStyle(
                              color: AppColors.success,
                              fontSize: 22,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _DS extends StatelessWidget {
  final String title;
  final Widget child;
  const _DS(this.title, this.child);
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark)),
          const SizedBox(height: 10),
          child,
        ],
      );
}

class _IR extends StatelessWidget {
  final IconData icon;
  final String label;
  const _IR(this.icon, this.label);
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(width: 10),
          Expanded(
              child: Text(label,
                  style:
                      const TextStyle(color: AppColors.textMid, fontSize: 13))),
        ],
      );
}

class _DocReviews extends StatefulWidget {
  final List<DoctorReview> reviews;
  final bool loading;
  final DoctorProfile doctor;
  final VoidCallback onReviewAdded;
  const _DocReviews(
      {required this.reviews,
      required this.loading,
      required this.doctor,
      required this.onReviewAdded});

  @override
  State<_DocReviews> createState() => _DocReviewsState();
}

class _DocReviewsState extends State<_DocReviews> {
  double _myRating = 5;
  final _commentC = TextEditingController();
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (auth.role == UserRole.patient)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04), blurRadius: 10)
                  ]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Write a Review',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark)),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(
                      5,
                      (i) => GestureDetector(
                        onTap: () => setState(() => _myRating = i + 1.0),
                        child: Icon(
                            i < _myRating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: const Color(0xFFFBBF24),
                            size: 28),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _commentC,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        hintText: 'Share your experience...'),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitting
                          ? null
                          : () async {
                              if (_commentC.text.trim().isEmpty) return;
                              setState(() => _submitting = true);
                              try {
                                await DB.submitReview(
                                    widget.doctor.id,
                                    auth.currentUser?.id,
                                    auth.currentUser?.name ?? 'Patient',
                                    _myRating,
                                    _commentC.text.trim());
                                _commentC.clear();
                                widget.onReviewAdded();
                                if (mounted)
                                  showSnack(context, 'Review submitted ✓',
                                      AppColors.success);
                              } catch (e) {
                                if (mounted)
                                  showSnack(
                                      context, 'Failed: $e', AppColors.error);
                              }
                              if (mounted) setState(() => _submitting = false);
                            },
                      child: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Text('Submit Review'),
                    ),
                  ),
                ],
              ),
            ),
          if (widget.loading)
            const Center(child: CircularProgressIndicator())
          else if (widget.reviews.isEmpty)
            const EmptyState(Icons.star_outline_rounded, 'No reviews yet',
                'Be the first to review this doctor')
          else
            ...widget.reviews.map(
              (r) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04), blurRadius: 10)
                    ]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: Text(r.patientName[0],
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.patientName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark)),
                              Text(
                                  '${r.date.day}/${r.date.month}/${r.date.year}',
                                  style: const TextStyle(
                                      color: AppColors.textLight,
                                      fontSize: 11)),
                            ],
                          ),
                        ),
                        Row(
                          children: List.generate(
                            5,
                            (si) => Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: si < r.rating
                                  ? const Color(0xFFFBBF24)
                                  : AppColors.textLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(r.comment,
                        style: const TextStyle(
                            color: AppColors.textMid,
                            fontSize: 13,
                            height: 1.5)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookTab extends StatefulWidget {
  final DoctorProfile doctor;
  const _BookTab({required this.doctor});

  @override
  State<_BookTab> createState() => _BookTabState();
}

class _BookTabState extends State<_BookTab> {
  DateTime _selDate = DateTime.now().add(const Duration(days: 1));
  String? _selSlot;
  final _notesC = TextEditingController();
  bool _booking = false;

  bool _dayOk(DateTime d) {
    const dn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return widget.doctor.availableDays.isEmpty ||
        widget.doctor.availableDays.contains(dn[d.weekday - 1]);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Date',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark)),
            const SizedBox(height: 12),
            SizedBox(
              height: 86,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 21,
                itemBuilder: (_, i) {
                  final d = DateTime.now().add(Duration(days: i + 1));
                  final avail = _dayOk(d);
                  final sel = _selDate.day == d.day &&
                      _selDate.month == d.month &&
                      _selDate.year == d.year;
                  const dn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  const mo = [
                    'Jan',
                    'Feb',
                    'Mar',
                    'Apr',
                    'May',
                    'Jun',
                    'Jul',
                    'Aug',
                    'Sep',
                    'Oct',
                    'Nov',
                    'Dec'
                  ];
                  return GestureDetector(
                    onTap: avail
                        ? () => setState(() {
                              _selDate = d;
                              _selSlot = null;
                            })
                        : null,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      width: 56,
                      decoration: BoxDecoration(
                        color: sel
                            ? AppColors.primary
                            : avail
                                ? Colors.white
                                : AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: sel
                                ? AppColors.primary
                                : avail
                                    ? AppColors.textLight.withOpacity(0.3)
                                    : Colors.transparent),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(dn[d.weekday - 1],
                              style: TextStyle(
                                  fontSize: 11,
                                  color: sel
                                      ? Colors.white70
                                      : avail
                                          ? AppColors.textMid
                                          : AppColors.textLight,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('${d.day}',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: sel
                                      ? Colors.white
                                      : avail
                                          ? AppColors.textDark
                                          : AppColors.textLight)),
                          Text(mo[d.month - 1],
                              style: TextStyle(
                                  fontSize: 9,
                                  color: sel
                                      ? Colors.white60
                                      : AppColors.textLight)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (!_dayOk(_selDate))
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: AppColors.warning.withOpacity(0.3))),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: AppColors.warning, size: 16),
                    SizedBox(width: 8),
                    Text('Doctor not available on this day',
                        style:
                            TextStyle(color: AppColors.warning, fontSize: 12)),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            const Text('Select Time Slot',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark)),
            const SizedBox(height: 12),
            widget.doctor.timeSlots.isEmpty
                ? const Text('No time slots configured yet.',
                    style: TextStyle(color: AppColors.textMid))
                : Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: widget.doctor.timeSlots.map((s) {
                      final sel = _selSlot == s;
                      final enabled = _dayOk(_selDate);
                      return GestureDetector(
                        onTap:
                            enabled ? () => setState(() => _selSlot = s) : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                              color: sel
                                  ? AppColors.primary
                                  : enabled
                                      ? Colors.white
                                      : AppColors.background,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: sel
                                      ? AppColors.primary
                                      : enabled
                                          ? AppColors.textLight.withOpacity(0.4)
                                          : Colors.transparent)),
                          child: Text(s,
                              style: TextStyle(
                                  color: sel
                                      ? Colors.white
                                      : enabled
                                          ? AppColors.textDark
                                          : AppColors.textLight,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                        ),
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 24),
            const Text('Reason for Visit (Optional)',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark)),
            const SizedBox(height: 10),
            TextField(
                controller: _notesC,
                maxLines: 3,
                decoration: const InputDecoration(
                    hintText: 'Describe your symptoms...')),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppColors.primary.withOpacity(0.2))),
              child: Row(
                children: [
                  const Icon(Icons.receipt_outlined,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: 10),
                  const Expanded(
                      child: Text('Consultation Fee',
                          style: TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w600))),
                  Text(
                      widget.doctor.fee > 0
                          ? 'PKR ${widget.doctor.fee}'
                          : 'Free',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_selSlot == null || !_dayOk(_selDate) || _booking)
                    ? null
                    : () => _confirm(context),
                style: ElevatedButton.styleFrom(
                    backgroundColor: (_selSlot == null || !_dayOk(_selDate))
                        ? AppColors.textLight
                        : AppColors.primary),
                child: _booking
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(_selSlot == null
                        ? 'Select a time slot first'
                        : 'Confirm Appointment — PKR ${widget.doctor.fee}'),
              ),
            ),
          ],
        ),
      );

  Future<void> _confirm(BuildContext ctx) async {
    final auth = ctx.read<AuthProvider>();
    final ap = ctx.read<AppointmentProvider>();
    if (auth.currentUser == null) {
      showSnack(ctx, 'Please log in first', AppColors.error);
      return;
    }
    setState(() => _booking = true);
    final ok = await ap.bookAppointment(
      patient: auth.currentUser!,
      doctor: widget.doctor,
      date: _selDate,
      timeSlot: _selSlot!,
      notes: _notesC.text.trim().isEmpty ? null : _notesC.text.trim(),
    );
    setState(() => _booking = false);
    if (ok && ctx.mounted) {
      Navigator.push(
          ctx,
          MaterialPageRoute(
              builder: (_) => BookingSuccessScreen(
                    doctorName: widget.doctor.name,
                    specialty: widget.doctor.specialty,
                    clinicName: widget.doctor.clinicName.isNotEmpty
                        ? widget.doctor.clinicName
                        : widget.doctor.hospital,
                    date: _selDate,
                    timeSlot: _selSlot!,
                    fee: widget.doctor.fee,
                  )));
    } else if (ctx.mounted) {
      showSnack(ctx, 'Booking failed. Please try again.', AppColors.error);
    }
  }
}
