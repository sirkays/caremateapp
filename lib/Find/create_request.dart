// ignore_for_file: prefer_const_constructors, file_names
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ─── 12-hour time extension ───────────────────────────────────────────────────
extension _TimeExt on TimeOfDay {
  int get hourOfPeriod {
    if (hour == 0 || hour == 12) return 12;
    return hour % 12;
  }

  String get label {
    final h = hourOfPeriod;
    final p = hour < 12 ? 'AM' : 'PM';
    return '$h $p';
  }
}

// ─── Responsive time-picker dialog ────────────────────────────────────────────
Future<TimeOfDay?> showHourPickerDialog(
    BuildContext context, TimeOfDay initial) async {
  int selectedHour = initial.hourOfPeriod;
  String selectedPeriod = initial.hour < 12 ? 'AM' : 'PM';

  return showDialog<TimeOfDay>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) {
        final primaryColor = Theme.of(ctx).primaryColor;
        final isDark = !AppTheme.isLightTheme;

        return Dialog(
          // Constrain width so it looks great on tablets too
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Title ──────────────────────────────────────────────────
                  Text(
                    'Select Hour',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── AM / PM toggle ─────────────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: ['AM', 'PM'].map((p) {
                        final active = selectedPeriod == p;
                        return GestureDetector(
                          onTap: () => setD(() => selectedPeriod = p),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 28, vertical: 10),
                            decoration: BoxDecoration(
                              color: active ? primaryColor : Colors.transparent,
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: Text(
                              p,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: active
                                    ? Colors.white
                                    : (isDark
                                    ? Colors.white54
                                    : Colors.black54),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Hour grid (1-12) ───────────────────────────────────────
                  LayoutBuilder(builder: (_, box) {
                    // 4 columns, square-ish cells
                    final cellSize = (box.maxWidth - 3 * 10) / 4;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: List.generate(12, (i) {
                        final h = i + 1;
                        final active = h == selectedHour;
                        return GestureDetector(
                          onTap: () => setD(() => selectedHour = h),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: cellSize,
                            height: cellSize * 0.65,
                            decoration: BoxDecoration(
                              color: active
                                  ? primaryColor
                                  : (isDark
                                  ? Colors.white10
                                  : Colors.lightBlue.shade50),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                '$h',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: active
                                      ? Colors.white
                                      : (isDark ? Colors.white70 : Colors.black87),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  }),

                  const SizedBox(height: 20),

                  // ── Actions ────────────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text('Cancel',
                            style: TextStyle(color: Colors.grey.shade500)),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10))),
                        onPressed: () {
                          int h24 = selectedPeriod == 'AM'
                              ? (selectedHour == 12 ? 0 : selectedHour)
                              : (selectedHour == 12 ? 12 : selectedHour + 12);
                          Navigator.pop(
                              ctx, TimeOfDay(hour: h24, minute: 0));
                        },
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

// ─── Days bottom sheet ─────────────────────────────────────────────────────────
void showDaysSheet(
    BuildContext context, List<String> selectedDays, VoidCallback onDone) {
  const weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => StatefulBuilder(
      builder: (ctx, setS) {
        final primaryColor = Theme.of(ctx).primaryColor;
        final bg = Theme.of(ctx).cardColor;

        return Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
              24, 20, 24, MediaQuery.of(ctx).padding.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text('Preferred Days',
                  style: Theme.of(ctx).textTheme.displayLarge!.copyWith(
                      fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('Select all days that work for you.',
                  style: Theme.of(ctx).textTheme.displayLarge!.copyWith(
                      fontSize: 12,
                      color: Theme.of(ctx).disabledColor)),
              const SizedBox(height: 24),
              // Day grid — 7 equal tiles
              LayoutBuilder(builder: (_, box) {
                final gap = 6.0;
                final tileW = (box.maxWidth - gap * 6) / 7;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: weekDays.map((day) {
                    final isOn = selectedDays.contains(day);
                    return GestureDetector(
                      onTap: () => setS(() {
                        isOn
                            ? selectedDays.remove(day)
                            : selectedDays.add(day);
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: tileW,
                        height: tileW * 1.3,
                        decoration: BoxDecoration(
                          color: isOn
                              ? primaryColor
                              : (AppTheme.isLightTheme
                              ? Colors.grey.shade100
                              : Colors.white10),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isOn ? primaryColor : Colors.transparent,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            day.substring(0, 1),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isOn
                                  ? Colors.white
                                  : Theme.of(ctx).disabledColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),
              const SizedBox(height: 8),
              // Day label row
              LayoutBuilder(builder: (_, box) {
                final gap = 6.0;
                final tileW = (box.maxWidth - gap * 6) / 7;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: weekDays.map((day) {
                    return SizedBox(
                      width: tileW,
                      child: Center(
                        child: Text(day,
                            style: Theme.of(ctx)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 9,
                                color: Theme.of(ctx).disabledColor)),
                      ),
                    );
                  }).toList(),
                );
              }),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onDone();
                  },
                  child: Text('Confirm',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

// ─── Main Screen ───────────────────────────────────────────────────────────────
class RequestinterviewStep1PlanScreen extends StatefulWidget {
  final String receiverUid;
  const RequestinterviewStep1PlanScreen(
      {super.key, required this.receiverUid});

  @override
  State<RequestinterviewStep1PlanScreen> createState() =>
      _RequestinterviewStep1PlanScreenState();
}

class _RequestinterviewStep1PlanScreenState
    extends State<RequestinterviewStep1PlanScreen> {
  final _descriptionController = TextEditingController();
  User? currentUser = FirebaseAuth.instance.currentUser;
  bool isSubmitting = false;
  List<String> selectedDays = [];
  TimeOfDay _fromTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _toTime = const TimeOfDay(hour: 17, minute: 0);

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (isSubmitting) return;
    setState(() => isSubmitting = true);
    try {
      if (currentUser == null) return;
      if (selectedDays.isEmpty || _descriptionController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all required fields.')),
        );
        return;
      }

      QuerySnapshot existing = await FirebaseFirestore.instance
          .collection('requests')
          .where('senderUid', isEqualTo: currentUser!.uid)
          .where('receiverUid', isEqualTo: widget.receiverUid)
          .limit(1)
          .get();

      String requestId;
      if (existing.docs.isNotEmpty) {
        requestId = existing.docs.first.id;
      } else {
        DocumentReference ref =
        await FirebaseFirestore.instance.collection('requests').add({
          'preferredDays': selectedDays,
          'fromTime': '${_fromTime.hour}:${_fromTime.minute}',
          'toTime': '${_toTime.hour}:${_toTime.minute}',
          'description': _descriptionController.text.trim(),
          'senderUid': currentUser!.uid,
          'receiverUid': widget.receiverUid,
          'active': true,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });
        requestId = ref.id;
      }

      await _createNotification(
          userId: currentUser!.uid,
          note: 'You just created a request for a caregiver',
          page: 'manage_request');
      await _createNotification(
          userId: widget.receiverUid,
          note: 'You have been requested by a customer.',
          page: 'manage_request');

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => RequestManagerScreen(requestId: requestId)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  Future<void> _createNotification(
      {required String userId,
        required String note,
        required String page}) async {
    try {
      await FirebaseFirestore.instance.collection('notifications').add({
        'user_id': userId,
        'note': note,
        'page': page,
        'others': {},
        'created_at': Timestamp.now(),
        'seen': false,
      });
    } catch (_) {}
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final isDark = !AppTheme.isLightTheme;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── App bar ────────────────────────────────────────────────────
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white10 : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.h31
                            : ConstanceData.dh31,
                        height: 18,
                      ),
                    ),
                  ),
                  Text(
                    'New Request',
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel',
                        style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                ],
              ),
            ),

            // ── Scrollable form ────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header text
                        Text('Setup a Request',
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          'Choose your preferred schedule and describe what you need.',
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 12,
                              color: Theme.of(context).disabledColor,
                              height: 1.4),
                        ),
                        const SizedBox(height: 28),

                        // ── SECTION: Days ────────────────────────────────
                        _SectionLabel(label: 'Preferred Days'),
                        const SizedBox(height: 10),
                        _FieldCard(
                          onTap: () => showDaysSheet(
                              context, selectedDays, () => setState(() {})),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today_outlined,
                                  size: 18, color: primaryColor),
                              const SizedBox(width: 12),
                              Expanded(
                                child: selectedDays.isEmpty
                                    ? Text('Tap to select days',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                        fontSize: 13,
                                        color: Theme.of(context)
                                            .disabledColor))
                                    : Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: selectedDays
                                      .map((d) => _DayChip(
                                      label: d,
                                      color: primaryColor))
                                      .toList(),
                                ),
                              ),
                              Icon(Icons.chevron_right,
                                  color: Theme.of(context).disabledColor,
                                  size: 20),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ── SECTION: Time range ───────────────────────────
                        _SectionLabel(label: 'Time Range'),
                        const SizedBox(height: 10),
                        // Responsive: side-by-side on wide, stacked on narrow
                        LayoutBuilder(builder: (_, box) {
                          final wide = box.maxWidth > 300;
                          final cards = [
                            _TimeCard(
                              label: 'From',
                              time: _fromTime.label,
                              icon: Icons.wb_sunny_outlined,
                              color: primaryColor,
                              onTap: () async {
                                final picked = await showHourPickerDialog(
                                    context, _fromTime);
                                if (picked != null) {
                                  setState(() => _fromTime = picked);
                                }
                              },
                            ),
                            _TimeCard(
                              label: 'To',
                              time: _toTime.label,
                              icon: Icons.nights_stay_outlined,
                              color: primaryColor,
                              onTap: () async {
                                final picked = await showHourPickerDialog(
                                    context, _toTime);
                                if (picked != null) {
                                  setState(() => _toTime = picked);
                                }
                              },
                            ),
                          ];
                          if (wide) {
                            return Row(
                              children: [
                                Expanded(child: cards[0]),
                                const SizedBox(width: 12),
                                Expanded(child: cards[1]),
                              ],
                            );
                          }
                          return Column(
                              children: [cards[0], const SizedBox(height: 12), cards[1]]);
                        }),

                        const SizedBox(height: 20),

                        // ── SECTION: Description ──────────────────────────
                        _SectionLabel(label: 'Request Description'),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white10 : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white12
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: TextField(
                            controller: _descriptionController,
                            maxLines: 5,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(fontSize: 13, height: 1.5),
                            decoration: InputDecoration(
                              hintText:
                              'Describe what kind of care is needed, any special requirements, etc.',
                              hintStyle: TextStyle(
                                  color: Theme.of(context).disabledColor,
                                  fontSize: 13),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.all(16),
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Bottom submit bar ──────────────────────────────────────────
            _BottomBar(
              receiverUid: widget.receiverUid,
              isSubmitting: isSubmitting,
              onSubmit: _submitRequest,
              safeBottom: safeBottom,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Small reusable widgets ────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: Theme.of(context).textTheme.displayLarge!.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).disabledColor,
    ),
  );
}

class _FieldCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const _FieldCard({required this.child, this.onTap});
  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? Colors.white10 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isDark ? Colors.white12 : Colors.grey.shade200),
        ),
        child: child,
      ),
    );
  }
}

class _TimeCard extends StatelessWidget {
  final String label;
  final String time;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _TimeCard({
    required this.label,
    required this.time,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white10 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isDark ? Colors.white12 : Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(
                        fontSize: 11,
                        color: Theme.of(context).disabledColor)),
                const SizedBox(height: 2),
                Text(time,
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(
                        fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const Spacer(),
            Icon(Icons.edit_outlined,
                size: 16, color: Theme.of(context).disabledColor),
          ],
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final String label;
  final Color color;
  const _DayChip({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding:
    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(label,
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: color)),
  );
}

/// Bottom bar: streams the caregiver's name from Firestore
class _BottomBar extends StatelessWidget {
  final String receiverUid;
  final bool isSubmitting;
  final VoidCallback onSubmit;
  final double safeBottom;

  const _BottomBar({
    required this.receiverUid,
    required this.isSubmitting,
    required this.onSubmit,
    required this.safeBottom,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    final isDark = !AppTheme.isLightTheme;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 14, 20, safeBottom + 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color:
            isDark ? Colors.transparent : Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius:
        const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(
            children: [
              // Caregiver info
              Expanded(
                child: FutureBuilder<DocumentSnapshot>(
                  future: FirebaseFirestore.instance
                      .collection('caregiver-info')
                      .doc(receiverUid)
                      .get(),
                  builder: (_, snap) {
                    String name = 'Caregiver';
                    String role = 'Professional Caregiver';
                    if (snap.hasData && snap.data!.exists) {
                      final d =
                      snap.data!.data() as Map<String, dynamic>;
                      name = d['fullName'] ?? name;
                      final skills =
                      (d['userProfessional']?['skill'] as List?);
                      if (skills != null && skills.isNotEmpty) {
                        role = skills.first['name'] ?? role;
                      }
                    }
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(role,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 11,
                                color: Theme.of(context).disabledColor)),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              // Submit button
              InkWell(
                onTap: isSubmitting ? null : onSubmit,
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: BoxDecoration(
                    color: isSubmitting ? Colors.grey : primaryColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: isSubmitting
                        ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5))
                        : const Text('Submit',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}