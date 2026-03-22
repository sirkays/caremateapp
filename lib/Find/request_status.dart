// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/auth/auth_gate.dart';
import 'package:caremate/messages/chat_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

// ─── Status badge colours ────────────────────────────────────────────────────
extension _StatusColour on String {
  Color get bg {
    switch (this) {
      case 'active':
        return const Color(0xFFE8F5E9);
      case 'pending':
        return const Color(0xFFFFF3E0);
      default:
        return const Color(0xFFFFEBEE);
    }
  }

  Color get fg {
    switch (this) {
      case 'active':
        return const Color(0xFF2E7D32);
      case 'pending':
        return const Color(0xFFE65100);
      default:
        return const Color(0xFFC62828);
    }
  }

  String get label => isEmpty ? '' : '${this[0].toUpperCase()}${substring(1)}';
}

// ─── Screen ──────────────────────────────────────────────────────────────────
class RequestManagerScreen extends StatefulWidget {
  final String requestId;
  final String page;
  const RequestManagerScreen(
      {super.key, required this.requestId, this.page = '0'});

  @override
  State<RequestManagerScreen> createState() => _RequestManagerScreenState();
}

class _RequestManagerScreenState extends State<RequestManagerScreen> {
  late Future<Map<String, dynamic>> _dataFuture;
  final _remarkController = TextEditingController();
  final _scrollController = ScrollController();
  final _remarkFocusNode = FocusNode();

  bool _isCaregiver = false;
  bool _isLoading = false;
  bool _isSubmitted = false;
  bool _cancelLoading = false;
  double _userRating = 0;
  String _submittedRemark = '';
  String _senderFullName = '';

  @override
  void initState() {
    super.initState();
    _dataFuture = _fetchData();
    _checkCaregiverStatus();
    _fetchFeedback();
    _remarkFocusNode.addListener(() {
      if (_remarkFocusNode.hasFocus) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _remarkController.dispose();
    _scrollController.dispose();
    _remarkFocusNode.dispose();
    super.dispose();
  }

  // ── Data fetching ──────────────────────────────────────────────────────────
  Future<void> _checkCaregiverStatus() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('caregiver-info')
        .doc(uid)
        .get();
    if (mounted) setState(() => _isCaregiver = doc.exists);
  }

  Future<Map<String, dynamic>> _fetchData() async {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final reqDoc = await FirebaseFirestore.instance
        .collection('requests')
        .doc(widget.requestId)
        .get();
    if (!reqDoc.exists) throw Exception('Request not found');

    final reqData = reqDoc.data() as Map<String, dynamic>;
    final receiverUid = reqData['receiverUid'] as String; // Caregiver
    final senderUid = reqData['senderUid'] as String; // Client

    // THE FIX: Figure out who the OTHER person in the chat should be
    final otherUserUid = (currentUid == receiverUid) ? senderUid : receiverUid;

    final results = await Future.wait([
      FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(receiverUid)
          .get(),
      FirebaseFirestore.instance
          .collection('Users')
          .doc(otherUserUid) // Fetch the OTHER person's profile instead of just the caregiver
          .get(),
    ]);

    return {
      'request': reqData,
      'caregiver_uid': receiverUid,
      'request_uid': reqDoc.id,
      // Pass this back as 'other_user'
      'other_user': results[1].data() as Map<String, dynamic>,
      'caregiver_info':
      results[0].exists ? results[0].data() as Map<String, dynamic> : null,
    };
  }

  Future<void> _fetchFeedback() async {
    try {
      final reqDoc = await FirebaseFirestore.instance
          .collection('requests')
          .doc(widget.requestId)
          .get();
      if (!reqDoc.exists) return;

      final reqData = reqDoc.data() as Map<String, dynamic>;
      final senderUid = reqData['senderUid'] as String? ?? '';

      final results = await Future.wait([
        FirebaseFirestore.instance
            .collection('user_feedback')
            .where('request_uid', isEqualTo: reqDoc.id)
            .get(),
        FirebaseFirestore.instance.collection('users').doc(senderUid).get(),
      ]);

      final feedbackSnap = results[0] as QuerySnapshot;
      final userSnap = results[1] as DocumentSnapshot;

      if (userSnap.exists) {
        _senderFullName =
            (userSnap.data() as Map<String, dynamic>)['fullName'] ?? '';
      }

      if (feedbackSnap.docs.isNotEmpty) {
        final d = feedbackSnap.docs.first.data() as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            _submittedRemark = d['remark'] ?? '';
            _userRating = (d['rating'] as num?)?.toDouble() ?? 0;
            _isSubmitted = true;
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _submitFeedback(String requestUid, String caregiverUid) async {
    if (_userRating == 0) {
      _showSnack('Please provide a rating.', isError: true);
      return;
    }
    if (_remarkController.text.trim().isEmpty) {
      _showSnack('Please enter a remark.', isError: true);
      return;
    }
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('user_feedback').add({
        'rating': _userRating,
        'remark': _remarkController.text.trim(),
        'fullName': _senderFullName,
        'created_at': Timestamp.now(),
        'updated_at': Timestamp.now(),
        'request_uid': requestUid,
        'caregiver_uid': caregiverUid,
      });
      if (mounted) {
        setState(() {
          _isSubmitted = true;
          _submittedRemark = _remarkController.text.trim();
        });
        _showSnack('Feedback submitted!');
      }
    } catch (_) {
      _showSnack('Failed to submit feedback.', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _cancelRequest() async {
    setState(() => _cancelLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('requests')
          .doc(widget.requestId)
          .update({'status': 'cancelled'});
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  RequestManagerScreen(requestId: widget.requestId)),
        );
      }
    } finally {
      if (mounted) setState(() => _cancelLoading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white)),
      backgroundColor:
          isError ? const Color(0xFFC62828) : const Color(0xFF2E7D32),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel Request',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
            'Are you sure? This will permanently cancel the request.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep it', style: TextStyle(color: Colors.grey)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              _cancelRequest();
            },
            child: const Text('Cancel Request'),
          ),
        ],
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    final safePadding = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── Top bar ────────────────────────────────────────────────────────
          _TopBar(
            onBack: () => widget.page == '0'
                ? Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (_) => AuthGate()))
                : Navigator.pop(context),
          ),

          // ── Body ───────────────────────────────────────────────────────────
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _dataFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting &&
                    !snap.hasData) {
                  return const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF53C4FE)));
                }
                if (snap.hasError || !snap.hasData) {
                  return Center(
                      child: Text('Error loading data',
                          style: TextStyle(
                              color: Theme.of(context).disabledColor)));
                }

                final req = snap.data!['request'] as Map<String, dynamic>;
                final info =
                    snap.data!['caregiver_info'] as Map<String, dynamic>?;
                final caregiverUid = snap.data!['caregiver_uid'] as String;
                final requestUid = snap.data!['request_uid'] as String;

                // THE FIX: Grab the other_user map we created in Step 1
                final otherUser =
                    snap.data!['other_user'] as Map<String, dynamic>;
                final status = req['status'] as String? ?? '';

                if (info == null) {
                  return const Center(child: Text('No caregiver data found'));
                }

                return SingleChildScrollView(
                  controller: _scrollController,
                  padding:
                      EdgeInsets.fromLTRB(16, 0, 16, safePadding.bottom + 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Caregiver card ─────────────────────────────
                          _CaregiverCard(
                            info: info,
                            caregiverUid: caregiverUid,
                            status: status,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 24),

                          // ── Info sections ─────────────────────────────
                          _InfoSection(
                            title: 'Description',
                            child: Text(
                              req['description'] ?? '—',
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(fontSize: 14, height: 1.6),
                            ),
                          ),
                          const SizedBox(height: 16),

                          _InfoSection(
                            title: 'Schedule',
                            child: _ScheduleChips(req: req),
                          ),
                          const SizedBox(height: 16),

                          // ── Cancel button ──────────────────────────────
                          if (status != 'cancelled')
                            _CancelButton(
                              isLoading: _cancelLoading,
                              onTap: _showCancelDialog,
                            ),

                          const SizedBox(height: 8),

                          // ── Rating section ─────────────────────────────
                          if (!_isCaregiver) ...[
                            if (status == 'active')
                              _InfoSection(
                                title: 'Rate this Caregiver',
                                child: _RatingSection(
                                  isSubmitted: _isSubmitted,
                                  userRating: _userRating,
                                  submittedRemark: _submittedRemark,
                                  remarkController: _remarkController,
                                  remarkFocusNode: _remarkFocusNode,
                                  isLoading: _isLoading,
                                  onRatingUpdate: (r) =>
                                      setState(() => _userRating = r),
                                  onSubmit: () =>
                                      _submitFeedback(requestUid, caregiverUid),
                                ),
                              )
                            else
                              _RatingUnavailableBanner(),
                            const SizedBox(height: 16),
                          ],

                          // ── Chat button ────────────────────────────────
// ── Chat button ────────────────────────────────
                          _ChatButton(
                            name: otherUser['fullName'] ??
                                'User', // Dynamically shows the correct name
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MessagesChatScreenAlt(
                                  fullName: otherUser['fullName'] ?? '',
                                  receiverEmail: otherUser['email'] ?? '',
                                  // Safely get the ID of the person we are chatting with
                                  receiverID: otherUser['uid'] ??
                                      ((FirebaseAuth
                                                  .instance.currentUser?.uid ==
                                              req['receiverUid'])
                                          ? req['senderUid']
                                          : req['receiverUid']),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Top Bar ─────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final VoidCallback onBack;
  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: MediaQuery.of(context).padding.top + 12,
        bottom: 12,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          bottom: BorderSide(
            color:
                AppTheme.isLightTheme ? Colors.grey.shade100 : Colors.white10,
          ),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onBack,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.isLightTheme
                    ? Colors.grey.shade100
                    : Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.asset(
                AppTheme.isLightTheme ? ConstanceData.h31 : ConstanceData.dh31,
                height: 18,
              ),
            ),
          ),
          const Spacer(),
          Text('Manage Request',
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(fontSize: 15, fontWeight: FontWeight.bold)),
          const Spacer(),
          const SizedBox(width: 40), // balance back button
        ],
      ),
    );
  }
}

// ─── Caregiver Profile Card ───────────────────────────────────────────────────
class _CaregiverCard extends StatelessWidget {
  final Map<String, dynamic> info;
  final String caregiverUid;
  final String status;
  final bool isDark;

  const _CaregiverCard({
    required this.info,
    required this.caregiverUid,
    required this.status,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final userInfo = info['userInfo'] as Map<String, dynamic>? ?? {};
    final avail = info['availabilityData'] as Map<String, dynamic>? ?? {};
    final care = info['userCare'] as Map<String, dynamic>? ?? {};
    final hours = avail['workingHours'] as Map<String, dynamic>? ?? {};
    final verified = info['verified'] == true;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.transparent : Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Avatar row ───────────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar + online indicator
                _AvatarWithStatus(
                    caregiverUid: caregiverUid, verified: verified),
                const SizedBox(width: 16),

                // Name + meta info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              userInfo['fullName'] ?? '—',
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Status badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: status.bg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(status.label,
                                style: TextStyle(
                                    color: status.fg,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Meta chips — wraps on small screens
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _MetaChip(
                            icon: ConstanceData.e01,
                            label: '${avail['locationPreferences'] ?? '—'}',
                          ),
                          _MetaChip(
                            icon: ConstanceData.h15,
                            label: _truncate(userInfo['address'] ?? '—', 22),
                          ),
                          _MetaChip(
                            icon: ConstanceData.b5,
                            label:
                                '${hours['start_time'] ?? '—'} – ${hours['end_time'] ?? '—'}',
                          ),
                          if ((care['count'] ?? '').isNotEmpty)
                            _MetaChip(
                              icon: ConstanceData.h16,
                              label: 'Care for ${_truncate(care['count'], 5)}',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // ── Rating stream ─────────────────────────────────────────────
            _RatingStreamRow(caregiverUid: caregiverUid),
          ],
        ),
      ),
    );
  }

  String _truncate(String s, int max) =>
      s.length > max ? '${s.substring(0, max)}…' : s;
}

// ─── Avatar with online dot ───────────────────────────────────────────────────
class _AvatarWithStatus extends StatelessWidget {
  final String caregiverUid;
  final bool verified;
  const _AvatarWithStatus({required this.caregiverUid, required this.verified});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream:
          FirebaseDatabase.instance.ref('users/$caregiverUid/status').onValue,
      builder: (_, dbSnap) {
        final isOnline =
            dbSnap.hasData && dbSnap.data?.snapshot.value == 'online';
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('Users')
              .doc(caregiverUid)
              .get(),
          builder: (_, userSnap) {
            ImageProvider img = AssetImage(ConstanceData.h10);
            if (userSnap.hasData && userSnap.data!.exists) {
              final d = userSnap.data!.data() as Map<String, dynamic>;
              final url = d['profileImageUrl'] as String?;
              if (url != null && url.isNotEmpty) {
                img = NetworkImage(url);
              }
            }
            return Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(radius: 32, backgroundImage: img),
                if (isOnline)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Theme.of(context).cardColor, width: 2),
                      ),
                    ),
                  ),
                if (verified)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Image.asset(ConstanceData.e02, height: 18),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

// ─── Meta chip ────────────────────────────────────────────────────────────────
class _MetaChip extends StatelessWidget {
  final String icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.isLightTheme ? Colors.grey.shade100 : Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(icon, height: 13),
          const SizedBox(width: 5),
          Text(label,
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 11, color: Theme.of(context).disabledColor)),
        ],
      ),
    );
  }
}

// ─── Rating stream row ────────────────────────────────────────────────────────
class _RatingStreamRow extends StatelessWidget {
  final String caregiverUid;
  const _RatingStreamRow({required this.caregiverUid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_feedback')
          .where('caregiver_uid', isEqualTo: caregiverUid)
          .snapshots(),
      builder: (_, snap) {
        int total = snap.data?.docs.length ?? 0;
        double avg = 0;
        if (total > 0) {
          double sum = 0;
          for (var d in snap.data!.docs) {
            final data = d.data() as Map<String, dynamic>;
            sum += (data['rating'] as num?)?.toDouble() ?? 0;
          }
          avg = sum / total;
        }
        return Row(
          children: [
            Image.asset(ConstanceData.h16, height: 16),
            const SizedBox(width: 5),
            Text(avg.toStringAsFixed(1),
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 13, fontWeight: FontWeight.bold)),
            const SizedBox(width: 4),
            Text('($total ${total == 1 ? 'review' : 'reviews'})',
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12, color: Theme.of(context).disabledColor)),
          ],
        );
      },
    );
  }
}

// ─── Info section wrapper ─────────────────────────────────────────────────────
class _InfoSection extends StatelessWidget {
  final String title;
  final Widget child;
  const _InfoSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.isLightTheme
                ? Colors.black.withOpacity(0.05)
                : Colors.transparent,
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// ─── Schedule chips ───────────────────────────────────────────────────────────
class _ScheduleChips extends StatelessWidget {
  final Map<String, dynamic> req;
  const _ScheduleChips({required this.req});

  @override
  Widget build(BuildContext context) {
    final days =
        (req['preferredDays'] as List?)?.map((e) => e.toString()).toList() ??
            [];
    final from = req['fromTime'] ?? '—';
    final to = req['toTime'] ?? '—';
    final primary = Theme.of(context).primaryColor;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...days.map((d) => _Chip(label: d, color: primary)),
        _Chip(
          label: '$from – $to',
          color: Colors.teal,
          icon: Icons.access_time_rounded,
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const _Chip({required this.label, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
          ],
          Text(label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

// ─── Cancel button ────────────────────────────────────────────────────────────
class _CancelButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onTap;
  const _CancelButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: isLoading ? null : onTap,
        style: TextButton.styleFrom(
          foregroundColor: Colors.red.shade700,
          padding: const EdgeInsets.symmetric(vertical: 10),
        ),
        child: isLoading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.red))
            : const Text('Cancel Request',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline)),
      ),
    );
  }
}

// ─── Rating section ───────────────────────────────────────────────────────────
class _RatingSection extends StatelessWidget {
  final bool isSubmitted;
  final double userRating;
  final String submittedRemark;
  final TextEditingController remarkController;
  final FocusNode remarkFocusNode;
  final bool isLoading;
  final ValueChanged<double> onRatingUpdate;
  final VoidCallback onSubmit;

  const _RatingSection({
    required this.isSubmitted,
    required this.userRating,
    required this.submittedRemark,
    required this.remarkController,
    required this.remarkFocusNode,
    required this.isLoading,
    required this.onRatingUpdate,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final isDark = !AppTheme.isLightTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stars
        if (isSubmitted)
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
              const SizedBox(width: 6),
              Text('Your rating: $userRating',
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          )
        else
          Center(
            child: RatingBar.builder(
              initialRating: userRating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemSize: 36,
              itemPadding: const EdgeInsets.symmetric(horizontal: 4),
              itemBuilder: (_, __) =>
                  const Icon(Icons.star_rounded, color: Colors.amber),
              onRatingUpdate: onRatingUpdate,
            ),
          ),

        const SizedBox(height: 16),

        // Remark
        if (isSubmitted)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: isDark ? Colors.white12 : Colors.grey.shade200),
            ),
            child: Text(submittedRemark,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 13, height: 1.5)),
          )
        else ...[
          Container(
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: isDark ? Colors.white12 : Colors.grey.shade200),
            ),
            child: TextField(
              controller: remarkController,
              focusNode: remarkFocusNode,
              maxLines: 3,
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Share your experience with this caregiver…',
                hintStyle: TextStyle(
                    color: Theme.of(context).disabledColor, fontSize: 13),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: isLoading ? null : onSubmit,
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : const Text('Submit Feedback',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Rating unavailable ───────────────────────────────────────────────────────
class _RatingUnavailableBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.lightBlue.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.lightBlue.shade700, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ratings are only available once the request is active.',
              style: TextStyle(
                  color: Colors.lightBlue.shade800, fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Chat button ──────────────────────────────────────────────────────────────
class _ChatButton extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const _ChatButton({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
        label: Text('Chat with $name',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}
