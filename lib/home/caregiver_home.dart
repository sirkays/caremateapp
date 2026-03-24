// ignore_for_file: prefer_const_constructors, annotate_overrides,
// prefer_const_literals_to_create_immutables, unnecessary_new

import 'package:cached_network_image/cached_network_image.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/caregiver_info/personal_info.dart';
import 'package:caremate/chat/chat_service.dart';
import 'package:caremate/home/24_notification_application.dart';
import 'package:caremate/messages/chat_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

// ─── Shimmer ──────────────────────────────────────────────────────────────────
class _Shimmer extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  final bool circle;
  const _Shimmer(
      {required this.width,
        required this.height,
        this.radius = 8,
        this.circle = false});

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _a;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    _a = Tween<double>(begin: 0.2, end: 0.8)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    return AnimatedBuilder(
      animation: _a,
      builder: (_, __) => Opacity(
        opacity: _a.value,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: isDark ? Colors.white12 : Colors.grey.shade300,
            shape:
            widget.circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius:
            widget.circle ? null : BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

// ─── Main screen ──────────────────────────────────────────────────────────────
class CareGiverHome extends StatefulWidget {
  final AnimationController animationController;
  const CareGiverHome({super.key, required this.animationController});

  @override
  State<CareGiverHome> createState() => _CareGiverHomeState();
}

class _CareGiverHomeState extends State<CareGiverHome>
    with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final ChatService _chatService = ChatService();

  String _username = '';
  String? _profileImageUrl;
  bool _profileComplete = true;
  bool _loadingProfile = true;

  // Selected resident state
  String? _selectedRequestId;
  String _selectedFullName = '';
  String _selectedEmail = '';
  String _selectedUid = '';
  String? _selectedLastMessage;
  String? _selectedFromTime;
  String? _selectedToTime;

  late final Future<List<_ResidentData>> _residentsFuture;

  @override
  void initState() {
    super.initState();
    widget.animationController.forward();
    _residentsFuture = _fetchResidents();
    _init();
  }

  Future<void> _init() async {
    await Future.wait([
      _loadUser(),
      _loadCaregiverInfo(),
      _loadProfileImage(),
    ]);
  }

  Future<void> _loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .get();
    if (mounted && doc.exists) {
      setState(() =>
      _username = (doc.data() as Map)['fullName'] ?? '');
    }
  }

  Future<void> _loadCaregiverInfo() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      // If no user is logged in, stop loading and return
      if (uid == null) {
        if (mounted) setState(() => _loadingProfile = false);
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(uid)
          .get();

      if (mounted) {
        setState(() {
          // 1. Explicitly check if the document exists in the database
          if (doc.exists && doc.data() != null) {
            _profileComplete = doc.data()?['completed'] == true;
          } else {
            // 2. If it doesn't exist yet, the profile is definitely incomplete
            _profileComplete = false;
          }

          // 3. Always set loading to false when done
          _loadingProfile = false;
        });
      }
    } catch (e) {
      // Prevent the UI from getting stuck if Firebase throws an error
      if (mounted) {
        setState(() => _loadingProfile = false);
      }
      debugPrint("Error loading caregiver info: $e");
    }
  }

  Future<void> _loadProfileImage() async {
    final url = await _authService.loadProfileImage();
    if (mounted) setState(() => _profileImageUrl = url);
  }

  Future<List<_ResidentData>> _fetchResidents() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final snap = await FirebaseFirestore.instance
        .collection('requests')
        .where('receiverUid', isEqualTo: uid)
        .where('status', isEqualTo: 'active')
        .get();

    final results = <_ResidentData>[];

    for (final doc in snap.docs) {
      final d = doc.data();
      final senderUid = d['senderUid'] as String? ?? '';
      final userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(senderUid)
          .get();
      final msgData = await _chatService.getLastMessage(senderUid);
      final formatted = ChatService.formatMessage(msgData);

      results.add(_ResidentData(
        requestId: doc.id,
        senderUid: senderUid,
        fullName: (userDoc.data() ?? {})['fullName'] ?? 'Unknown',
        email: (userDoc.data() ?? {})['email'] ?? '',
        fromTime: d['fromTime'] ?? '',
        toTime: d['toTime'] ?? '',
        lastMessage: formatted['lastMessage'] ?? '',
        formattedDate: formatted['formattedDate'] ?? '',
      ));
    }

    // Auto-select first resident
    if (results.isNotEmpty && _selectedRequestId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _selectResident(results.first);
      });
    }

    return results;
  }

  void _selectResident(_ResidentData r) {
    setState(() {
      _selectedRequestId = r.requestId;
      _selectedFullName = r.fullName;
      _selectedEmail = r.email;
      _selectedUid = r.senderUid;
      _selectedLastMessage = r.lastMessage;
      _selectedFromTime = r.fromTime;
      _selectedToTime = r.toTime;
    });
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    final safePad = MediaQuery.of(context).padding;
    final screenW = MediaQuery.of(context).size.width;

    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (_, __) => FadeTransition(
        opacity: widget.animationController,
        child: Transform.translate(
          offset:
          Offset(0, 30 * (1.0 - widget.animationController.value)),
          child: Scaffold(
            backgroundColor:
            Theme.of(context).scaffoldBackgroundColor,
            body: SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  // ── Header ───────────────────────────────────────
                  SliverToBoxAdapter(
                      child: _Header(
                        username: _username,
                        profileImageUrl: _profileImageUrl,
                        userId: user?.uid ?? '',
                        isDark: isDark,
                        primary: primary,
                      )),

                  // ── Profile incomplete banner ─────────────────────
                  if (!_loadingProfile && !_profileComplete)
                    SliverToBoxAdapter(
                      child: _ProfileBanner(
                        primary: primary,
                        onUpdateTap: () async {
                          // Wait for the user to return from the form
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => UserDetailsPage()),
                          );

                          // Force a UI refresh when they come back
                          if (mounted) {
                            setState(() {
                              _loadingProfile = true;
                            });
                            await _loadCaregiverInfo();
                          }
                        },
                      ),
                    ),

                  // ── Current Resident card ─────────────────────────
                  SliverToBoxAdapter(
                    child: _CurrentResidentCard(
                      fullName: _selectedFullName,
                      fromTime: _selectedFromTime,
                      toTime: _selectedToTime,
                      uid: _selectedUid,
                      email: _selectedEmail,
                      lastMessage: _selectedLastMessage,
                      primary: primary,
                      isDark: isDark,
                      onTap: _selectedUid.isNotEmpty
                          ? () => _showResidentSheet(context)
                          : null,
                    ),
                  ),

                  // ── Section header ────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                      child: Row(
                        children: [
                          Text('Active Cares',
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          FutureBuilder<List<_ResidentData>>(
                            future: _residentsFuture,
                            builder: (_, s) {
                              final count =
                                  s.data?.length ?? 0;
                              if (count == 0) {
                                return const SizedBox.shrink();
                              }
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: primary.withOpacity(0.12),
                                  borderRadius:
                                  BorderRadius.circular(12),
                                ),
                                child: Text('$count',
                                    style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: primary)),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Residents grid / list ────────────────────────
                  SliverToBoxAdapter(
                    child: FutureBuilder<List<_ResidentData>>(
                      future: _residentsFuture,
                      builder: (context, snap) {
                        if (snap.connectionState ==
                            ConnectionState.waiting &&
                            !snap.hasData) {
                          return _ResidentsSkeleton(
                              screenW: screenW);
                        }
                        if (!snap.hasData ||
                            snap.data!.isEmpty) {
                          return _EmptyResidents(
                              primary: primary);
                        }
                        return _ResidentsGrid(
                          residents: snap.data!,
                          selectedId: _selectedRequestId,
                          onSelect: _selectResident,
                          screenW: screenW,
                          primary: primary,
                          isDark: isDark,
                        );
                      },
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: SizedBox(
                        height: safePad.bottom + 100),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showResidentSheet(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    final safePad = MediaQuery.of(context).padding;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius:
          const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.fromLTRB(
            24, 16, 24, safePad.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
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
            // Avatar
            _AvatarWithOnline(uid: _selectedUid, size: 72),
            const SizedBox(height: 14),
            Text(_selectedFullName,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.bold)),
            if (_selectedLastMessage?.isNotEmpty == true) ...[
              const SizedBox(height: 6),
              Text(
                _selectedLastMessage!.length > 50
                    ? '${_selectedLastMessage!.substring(0, 50)}…'
                    : _selectedLastMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 13,
                    color: Theme.of(context).disabledColor,
                    height: 1.4),
              ),
            ],
            const SizedBox(height: 24),
            // Schedule pill
            if (_selectedFromTime != null &&
                _selectedToTime != null)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.access_time_rounded,
                        size: 14, color: primary),
                    const SizedBox(width: 6),
                    Text(
                        'Today  $_selectedFromTime – $_selectedToTime',
                        style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Divider(
                color: isDark
                    ? Colors.white12
                    : Colors.grey.shade100),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MessagesChatScreenAlt(
                        fullName: _selectedFullName,
                        receiverEmail: _selectedEmail,
                        receiverID: _selectedUid,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 18),
                label: const Text('Send a Message',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close',
                  style: TextStyle(
                      color: Theme.of(context).disabledColor,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────
class _ResidentData {
  final String requestId;
  final String senderUid;
  final String fullName;
  final String email;
  final String fromTime;
  final String toTime;
  final String lastMessage;
  final String formattedDate;
  const _ResidentData({
    required this.requestId,
    required this.senderUid,
    required this.fullName,
    required this.email,
    required this.fromTime,
    required this.toTime,
    required this.lastMessage,
    required this.formattedDate,
  });
}

// ─── Header ───────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  final String username;
  final String? profileImageUrl;
  final String userId;
  final bool isDark;
  final Color primary;

  const _Header({
    required this.username,
    required this.profileImageUrl,
    required this.userId,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          // Avatar
          ClipOval(
            child: profileImageUrl != null
                ? CachedNetworkImage(
              imageUrl: profileImageUrl!,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  _Shimmer(width: 52, height: 52, circle: true),
              errorWidget: (_, __, ___) => Image.asset(
                  ConstanceData.b26,
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover),
            )
                : Image.asset(ConstanceData.b26,
                width: 52, height: 52, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Good Day!',
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(
                        fontSize: 12,
                        color:
                        Theme.of(context).disabledColor)),
                const SizedBox(height: 2),
                username.isEmpty
                    ? _Shimmer(width: 120, height: 14, radius: 6)
                    : Text(username,
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          // Notification bell
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('notifications')
                .where('user_id', isEqualTo: userId)
                .where('seen', isEqualTo: false)
                .snapshots(),
            builder: (context, snap) {
              final count = snap.data?.docs.length ?? 0;
              return InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          NotificationApplicationScreen()),
                ),
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white10
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Image.asset(ConstanceData.h7,
                            height: 20),
                      ),
                    ),
                    if (count > 0)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFA4169),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            count > 9 ? '9+' : '$count',
                            style: const TextStyle(
                                fontSize: 9,
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── Profile incomplete banner ────────────────────────────────────────────────
class _ProfileBanner extends StatelessWidget {
  final Color primary;
  final VoidCallback onUpdateTap; // 1. Add this callback

  const _ProfileBanner({
    required this.primary,
    required this.onUpdateTap, // 2. Require it in the constructor
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFFE9870).withOpacity(0.15),
              const Color(0xFFFE9870).withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFE9870).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFE9870).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: Color(0xFFFE9870), size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Your caregiver profile is incomplete',
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFFE9870)),
              ),
            ),
            InkWell(
              onTap: onUpdateTap, // 3. Use the callback here instead of Navigator.push
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFE9870),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Update',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Current resident card ────────────────────────────────────────────────────
class _CurrentResidentCard extends StatelessWidget {
  final String fullName;
  final String? fromTime;
  final String? toTime;
  final String uid;
  final String email;
  final String? lastMessage;
  final Color primary;
  final bool isDark;
  final VoidCallback? onTap;

  const _CurrentResidentCard({
    required this.fullName,
    required this.fromTime,
    required this.toTime,
    required this.uid,
    required this.email,
    required this.lastMessage,
    required this.primary,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEmpty = uid.isEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Current Resident',
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(
                  fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: isEmpty
                    ? null
                    : LinearGradient(
                  colors: [
                    primary.withOpacity(0.9),
                    primary.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                color: isEmpty
                    ? (isDark ? Colors.white10 : Colors.grey.shade50)
                    : null,
                borderRadius: BorderRadius.circular(20),
                border: isEmpty
                    ? Border.all(
                    color: isDark
                        ? Colors.white12
                        : Colors.grey.shade200)
                    : null,
                boxShadow: isEmpty
                    ? null
                    : [
                  BoxShadow(
                    color: primary.withOpacity(0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: isEmpty
                  ? Row(
                children: [
                  Icon(Icons.person_search_rounded,
                      color: Theme.of(context).disabledColor,
                      size: 28),
                  const SizedBox(width: 12),
                  Text('No active resident assigned',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(
                          fontSize: 13,
                          color: Theme.of(context)
                              .disabledColor)),
                ],
              )
                  : Row(
                children: [
                  _AvatarWithOnline(uid: uid, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(fullName,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        if (fromTime != null &&
                            toTime != null)
                          Row(children: [
                            const Icon(
                                Icons.access_time_rounded,
                                size: 12,
                                color: Colors.white70),
                            const SizedBox(width: 4),
                            Text(
                                'Today  $fromTime – $toTime',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70)),
                          ]),
                        if (lastMessage?.isNotEmpty == true)
                          ...[
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(
                                  Icons
                                      .chat_bubble_outline_rounded,
                                  size: 12,
                                  color: Colors.white60),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  lastMessage!.length > 30
                                      ? '${lastMessage!.substring(0, 30)}…'
                                      : lastMessage!,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white60),
                                ),
                              ),
                            ]),
                          ],
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Colors.white70, size: 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Residents responsive grid ────────────────────────────────────────────────
class _ResidentsGrid extends StatelessWidget {
  final List<_ResidentData> residents;
  final String? selectedId;
  final ValueChanged<_ResidentData> onSelect;
  final double screenW;
  final Color primary;
  final bool isDark;

  const _ResidentsGrid({
    required this.residents,
    required this.selectedId,
    required this.onSelect,
    required this.screenW,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    // Phone: horizontal scroll row | Tablet: wrap grid
    final isTablet = screenW >= 600;

    if (!isTablet) {
      return SizedBox(
        height: 130,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: residents.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) => _ResidentTile(
            data: residents[i],
            isSelected: selectedId == residents[i].requestId,
            onTap: () => onSelect(residents[i]),
            primary: primary,
            isDark: isDark,
          ),
        ),
      );
    }

    // Tablet: grid wrap
    const gap = 14.0;
    const hPad = 20.0;
    final cols = screenW < 900 ? 3 : 4;
    final tileW =
        (screenW - hPad * 2 - gap * (cols - 1)) / cols;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: hPad),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: residents
            .map((r) => SizedBox(
          width: tileW,
          child: _ResidentTile(
            data: r,
            isSelected: selectedId == r.requestId,
            onTap: () => onSelect(r),
            primary: primary,
            isDark: isDark,
            compact: false,
          ),
        ))
            .toList(),
      ),
    );
  }
}

// ─── Single resident tile ─────────────────────────────────────────────────────
class _ResidentTile extends StatelessWidget {
  final _ResidentData data;
  final bool isSelected;
  final VoidCallback onTap;
  final Color primary;
  final bool isDark;
  final bool compact;

  const _ResidentTile({
    required this.data,
    required this.isSelected,
    required this.onTap,
    required this.primary,
    required this.isDark,
    this.compact = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: compact ? 90 : null,
        padding: EdgeInsets.all(compact ? 10 : 14),
        decoration: BoxDecoration(
          color: isSelected
              ? primary.withOpacity(0.1)
              : (isDark ? Colors.white10 : Colors.grey.shade50),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? primary.withOpacity(0.5)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: compact
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _AvatarWithOnline(uid: data.senderUid, size: 54),
            const SizedBox(height: 6),
            Text(
              data.fullName.split(' ').first,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: isSelected
                    ? primary
                    : Theme.of(context).disabledColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (isSelected) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('active',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ],
        )
        // Tablet: horizontal layout inside tile
            : Row(
          children: [
            _AvatarWithOnline(uid: data.senderUid, size: 48),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(data.fullName,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? primary
                              : null),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(
                      '${data.fromTime} – ${data.toTime}',
                      style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context)
                              .disabledColor)),
                ],
              ),
            ),
            if (isSelected)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Avatar with online indicator ────────────────────────────────────────────
class _AvatarWithOnline extends StatelessWidget {
  final String uid;
  final double size;
  const _AvatarWithOnline({required this.uid, required this.size});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance
          .ref('users/$uid/status')
          .onValue,
      builder: (_, dbSnap) {
        final isOnline = dbSnap.hasData &&
            dbSnap.data?.snapshot.value == 'online';
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('Users')
              .doc(uid)
              .get(),
          builder: (_, snap) {
            String? url;
            if (snap.hasData && snap.data!.exists) {
              url = (snap.data!.data()
              as Map<String, dynamic>)['profileImageUrl'] as String?;
            }
            return Stack(
              clipBehavior: Clip.none,
              children: [
                ClipOval(
                  child: SizedBox(
                    width: size,
                    height: size,
                    child: url?.isNotEmpty == true
                        ? CachedNetworkImage(
                      imageUrl: url!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => _Shimmer(
                          width: size,
                          height: size,
                          circle: true),
                      errorWidget: (_, __, ___) =>
                          Image.asset(ConstanceData.h10,
                              fit: BoxFit.cover),
                    )
                        : Image.asset(ConstanceData.h10,
                        fit: BoxFit.cover),
                  ),
                ),
                if (isOnline)
                  Positioned(
                    bottom: 1,
                    right: 1,
                    child: Container(
                      width: size * 0.24,
                      height: size * 0.24,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Theme.of(context).cardColor,
                            width: 1.5),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

// ─── Empty residents ──────────────────────────────────────────────────────────
class _EmptyResidents extends StatelessWidget {
  final Color primary;
  const _EmptyResidents({required this.primary});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.isLightTheme
              ? Colors.grey.shade50
              : Colors.white10,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: AppTheme.isLightTheme
                  ? Colors.grey.shade200
                  : Colors.white12),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.people_outline_rounded,
                  size: 28, color: primary),
            ),
            const SizedBox(height: 12),
            Text('No active cares',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Active requests will appear here',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 12,
                    color: Theme.of(context).disabledColor)),
          ],
        ),
      ),
    );
  }
}

// ─── Residents skeleton ───────────────────────────────────────────────────────
class _ResidentsSkeleton extends StatelessWidget {
  final double screenW;
  const _ResidentsSkeleton({required this.screenW});

  @override
  Widget build(BuildContext context) {
    if (screenW < 600) {
      return SizedBox(
        height: 130,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: 4,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, __) => Container(
            width: 90,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.isLightTheme
                  ? Colors.grey.shade50
                  : Colors.white10,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Shimmer(width: 54, height: 54, circle: true),
                const SizedBox(height: 8),
                _Shimmer(width: 60, height: 10, radius: 5),
              ],
            ),
          ),
        ),
      );
    }

    const gap = 14.0;
    const hPad = 20.0;
    final cols = screenW < 900 ? 3 : 4;
    final tileW =
        (screenW - hPad * 2 - gap * (cols - 1)) / cols;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: hPad),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: List.generate(
          cols,
              (_) => SizedBox(
            width: tileW,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.isLightTheme
                    ? Colors.grey.shade50
                    : Colors.white10,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: const [
                _Shimmer(width: 48, height: 48, circle: true),
                SizedBox(width: 10),
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Shimmer(width: 80, height: 12, radius: 6),
                      SizedBox(height: 6),
                      _Shimmer(width: 60, height: 10, radius: 5),
                    ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}