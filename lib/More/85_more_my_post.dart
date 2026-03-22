// ignore_for_file: prefer_const_constructors, file_names

import 'dart:math';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:caremate/More/make_payment.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart' as rtdb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ─── Shimmer box ──────────────────────────────────────────────────────────────
class _Shimmer extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  final bool circle;
  const _Shimmer({
    required this.width,
    required this.height,
    this.radius = 8,
    this.circle = false,
  });

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.25, end: 0.85)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Opacity(
        opacity: _anim.value,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: isDark ? Colors.white12 : Colors.grey.shade300,
            shape: widget.circle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.circle
                ? null
                : BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

// ─── Status colours ───────────────────────────────────────────────────────────
extension _StatusExt on String {
  Color get bg {
    switch (this) {
      case 'active':   return const Color(0xFFE8F5E9);
      case 'pending':  return const Color(0xFFFFF3E0);
      default:         return const Color(0xFFFFEBEE);
    }
  }
  Color get fg {
    switch (this) {
      case 'active':   return const Color(0xFF2E7D32);
      case 'pending':  return const Color(0xFFE65100);
      default:         return const Color(0xFFC62828);
    }
  }
  String get display =>
      isEmpty ? '' : '${this[0].toUpperCase()}${substring(1)}';
}

// ─── Screen ───────────────────────────────────────────────────────────────────
class MoreMyPostScreen extends StatefulWidget {
  final String page;
  const MoreMyPostScreen({super.key, this.page = '1'});

  @override
  State<MoreMyPostScreen> createState() => _MoreMyPostScreenState();
}

class _MoreMyPostScreenState extends State<MoreMyPostScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final Map<String, String?> _avatarCache = {};

  String _filter = 'active';
  int _visibleCount = 5;
  late final TabController _tabCtrl;

  static const _filters = ['active', 'pending', 'cancelled'];
  static const _filterLabels = ['Active', 'Pending', 'Closed'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (!_tabCtrl.indexIsChanging) {
          setState(() {
            _filter = _filters[_tabCtrl.index];
            _visibleCount = 5;
          });
        }
      });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Stream<QuerySnapshot> get _stream {
    final uid = _authService.getCurrentUser()!.uid;
    Query q = FirebaseFirestore.instance
        .collection('requests')
        .where(Filter.or(
      Filter('receiverUid', isEqualTo: uid),
      Filter('senderUid', isEqualTo: uid),
    ))
        .where('status', isEqualTo: _filter);
    return q.snapshots();
  }

  Future<String?> _avatar(String uid) async {
    if (_avatarCache.containsKey(uid)) return _avatarCache[uid];
    try {
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(uid)
          .get();
      if (doc.exists) {
        final url = (doc.data() as Map)['profileImageUrl'] as String?;
        return _avatarCache[uid] = (url?.isNotEmpty == true) ? url : null;
      }
    } catch (_) {}
    return _avatarCache[uid] = null;
  }

  Future<bool> _subscriptionExpired() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return true;
    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get();
    if (!doc.exists) return true;
    final d = doc.data()!;
    if (d['userType'] == 'giver') return false;
    final ts = d['userSubscriptionExpireDate'] as Timestamp?;
    return ts == null || ts.toDate().isBefore(DateTime.now());
  }

  String _fmt(Timestamp? ts) {
    if (ts == null) return '—';
    return DateFormat('EEE, MMM d').format(ts.toDate());
  }

  static const _dayKeys = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _dayLetters = {
    'Mon': 'M', 'Tue': 'T', 'Wed': 'W',
    'Thu': 'T', 'Fri': 'F', 'Sat': 'S', 'Sun': 'S',
  };

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    final safePad = MediaQuery.of(context).padding;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  if (widget.page == '1')
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white10
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Image.asset(
                          AppTheme.isLightTheme
                              ? ConstanceData.h31
                              : ConstanceData.dh31,
                          height: 18,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 38),
                  const Spacer(),
                  Text('My Requests',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  const Spacer(),
                  const SizedBox(width: 38),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Tab bar ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white10
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: TabBar(
                  controller: _tabCtrl,
                  indicator: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: Colors.white,
                  unselectedLabelColor:
                  Theme.of(context).disabledColor,
                  labelStyle: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold),
                  unselectedLabelStyle:
                  const TextStyle(fontSize: 12),
                  dividerColor: Colors.transparent,
                  tabs: _filterLabels
                      .map((l) => Tab(text: l))
                      .toList(),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── List ─────────────────────────────────────────────────────
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _stream,
                builder: (context, snap) {
                  if (snap.connectionState ==
                      ConnectionState.waiting &&
                      !snap.hasData) {
                    return _SkeletonList();
                  }
                  if (!snap.hasData ||
                      snap.data!.docs.isEmpty) {
                    return _EmptyState(filter: _filter);
                  }

                  final docs = snap.data!.docs;
                  final show = min(_visibleCount, docs.length);
                  final hasMore = docs.length > _visibleCount;

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth < 600
                          ? 1
                          : constraints.maxWidth < 900
                          ? 2
                          : 3;

                      if (cols == 1) {
                        // Phone: plain vertical list
                        return ListView.builder(
                          padding: EdgeInsets.fromLTRB(
                              16, 4, 16, safePad.bottom + 24),
                          itemCount: hasMore ? show + 1 : show,
                          itemBuilder: (context, i) {
                            if (i == show) {
                              return _LoadMoreButton(
                                  onTap: () => setState(
                                          () => _visibleCount += 5));
                            }
                            return _RequestCard(
                              doc: docs[i],
                              avatar: _avatar,
                              subscriptionExpired: _subscriptionExpired,
                              fmt: _fmt,
                              dayKeys: _dayKeys,
                              dayLetters: _dayLetters,
                              page: widget.page,
                            );
                          },
                        );
                      }

                      // Tablet / large screen: Wrap so each card sizes
                      // to its own content — no fixed aspect ratio waste.
                      const gap = 14.0;
                      const hPad = 16.0;
                      final itemW = (constraints.maxWidth -
                          hPad * 2 -
                          gap * (cols - 1)) /
                          cols;

                      final cardItems = List.generate(show, (i) {
                        return SizedBox(
                          width: itemW,
                          child: _RequestCard(
                            doc: docs[i],
                            avatar: _avatar,
                            subscriptionExpired: _subscriptionExpired,
                            fmt: _fmt,
                            dayKeys: _dayKeys,
                            dayLetters: _dayLetters,
                            page: widget.page,
                          ),
                        );
                      });

                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                            hPad, 4, hPad, safePad.bottom + 24),
                        child: Column(
                          children: [
                            Wrap(
                              spacing: gap,
                              runSpacing: gap,
                              children: cardItems,
                            ),
                            if (hasMore) ...[
                              const SizedBox(height: 8),
                              _LoadMoreButton(
                                  onTap: () => setState(
                                          () => _visibleCount += 5)),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Request card ─────────────────────────────────────────────────────────────
class _RequestCard extends StatelessWidget {
  final QueryDocumentSnapshot doc;
  final Future<String?> Function(String) avatar;
  final Future<bool> Function() subscriptionExpired;
  final String Function(Timestamp?) fmt;
  final List<String> dayKeys;
  final Map<String, String> dayLetters;
  final String page;

  const _RequestCard({
    required this.doc,
    required this.avatar,
    required this.subscriptionExpired,
    required this.fmt,
    required this.dayKeys,
    required this.dayLetters,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    final receiverUid = data['receiverUid'] as String? ?? '';
    final status = data['status'] as String? ?? '';
    final preferredDays =
    List<String>.from(data['preferredDays'] ?? []);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.transparent
                  : Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Top: avatar + description + status ────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar with online dot
                  _AvatarCell(
                      uid: receiverUid, avatar: avatar),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        // Description
                        Text(
                          _truncate(
                              data['description'] ?? '', 60),
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              height: 1.4),
                        ),
                        const SizedBox(height: 8),
                        // Caregiver name row
                        StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('Users')
                              .doc(receiverUid)
                              .snapshots(),
                          builder: (_, us) {
                            final name = us.hasData &&
                                us.data!.exists
                                ? (us.data!.data()
                            as Map)['fullName']
                                ?.toString() ??
                                '—'
                                : '—';
                            return Row(children: [
                              Icon(Icons.person_outline_rounded,
                                  size: 14,
                                  color: Theme.of(context)
                                      .disabledColor),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  _truncate(name, 30),
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .disabledColor),
                                ),
                              ),
                            ]);
                          },
                        ),
                        const SizedBox(height: 4),
                        // Address row
                        StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('caregiver-info')
                              .doc(receiverUid)
                              .snapshots(),
                          builder: (_, cs) {
                            String addr = '—';
                            if (cs.hasData && cs.data!.exists) {
                              final raw = cs.data!.data() as Map<String, dynamic>;
                              final userInfo = raw['userInfo'] as Map<String, dynamic>?;
                              addr = userInfo?['address']?.toString() ?? '—';
                            }
                            return Row(children: [
                              Icon(
                                  Icons.location_on_outlined,
                                  size: 14,
                                  color: Theme.of(context)
                                      .disabledColor),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  _truncate(addr, 35),
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .disabledColor),
                                ),
                              ),
                            ]);
                          },
                        ),
                      ],
                    ),
                  ),
                  // Status badge
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: status.bg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(status.display,
                        style: TextStyle(
                            color: status.fg,
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Divider(
                height: 1,
                indent: 14,
                endIndent: 14,
                color: isDark
                    ? Colors.white10
                    : Colors.grey.shade100),
            const SizedBox(height: 12),

            // ── Meta row: date + hours ────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  _MetaPill(
                    icon: Icons.calendar_today_outlined,
                    label: fmt(data['createdAt'] as Timestamp?),
                    color: primary,
                  ),
                  const SizedBox(width: 8),
                  _MetaPill(
                    icon: Icons.access_time_rounded,
                    label:
                    '${data['fromTime'] ?? '—'} – ${data['toTime'] ?? '—'}',
                    color: Colors.teal,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ── Day tiles ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: dayKeys.map((d) {
                  final on = preferredDays.contains(d);
                  // Each tile is 1/7th of available width minus card padding
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: on
                          ? primary
                          : (isDark
                          ? Colors.white10
                          : Colors.grey.shade100),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        dayLetters[d] ?? '',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: on
                              ? Colors.white
                              : Theme.of(context).disabledColor,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 14),

            // ── Action button ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: FutureBuilder<bool>(
                future: subscriptionExpired(),
                builder: (context, snap) {
                  if (snap.connectionState ==
                      ConnectionState.waiting) {
                    return Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white10
                            : Colors.grey.shade100,
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                    );
                  }

                  final expired = snap.data ?? true;

                  if (expired) {
                    return SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: FilledButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  MakePaymentScreen()),
                        ),
                        icon: const Icon(
                            Icons.star_rounded,
                            size: 16),
                        label: const Text('Subscribe',
                            style: TextStyle(
                                fontWeight:
                                FontWeight.bold)),
                        style: FilledButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(
                                  14)),
                        ),
                      ),
                    );
                  }

                  return SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              RequestManagerScreen(
                                requestId: doc.id,
                                page: page,
                              ),
                        ),
                      ),
                      icon: const Icon(
                          Icons.open_in_new_rounded,
                          size: 15),
                      label: const Text('View Request',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                      style: FilledButton.styleFrom(
                        backgroundColor:
                        const Color(0xFF53C4FE),
                        shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(14)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _truncate(String s, int max) =>
      s.length > max ? '${s.substring(0, max)}…' : s;
}

// ─── Avatar cell with online indicator ───────────────────────────────────────
class _AvatarCell extends StatelessWidget {
  final String uid;
  final Future<String?> Function(String) avatar;
  const _AvatarCell({required this.uid, required this.avatar});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<rtdb.DatabaseEvent>(
      stream: rtdb.FirebaseDatabase.instance
          .ref('users/$uid/status')
          .onValue,
      builder: (_, dbSnap) {
        final isOnline = dbSnap.hasData &&
            dbSnap.data?.snapshot.value == 'online';
        return FutureBuilder<String?>(
          future: avatar(uid),
          builder: (_, imgSnap) {
            final url = imgSnap.data;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                ClipOval(
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: url != null
                        ? CachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          _Shimmer(
                              width: 56,
                              height: 56,
                              circle: true),
                      errorWidget: (_, __, ___) =>
                          Image.asset(
                              ConstanceData.h10,
                              fit: BoxFit.cover),
                    )
                        : imgSnap.connectionState ==
                        ConnectionState.waiting
                        ? _Shimmer(
                        width: 56,
                        height: 56,
                        circle: true)
                        : Image.asset(ConstanceData.h10,
                        fit: BoxFit.cover),
                  ),
                ),
                if (isOnline)
                  Positioned(
                    bottom: 1,
                    right: 1,
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Theme.of(context).cardColor,
                            width: 2),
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

// ─── Meta pill ────────────────────────────────────────────────────────────────
class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _MetaPill(
      {required this.icon,
        required this.label,
        required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color)),
        ],
      ),
    );
  }
}

// ─── Load more button ─────────────────────────────────────────────────────────
class _LoadMoreButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LoadMoreButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.expand_more_rounded, size: 18),
          label: const Text('Load more',
              style: TextStyle(fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).primaryColor,
            side: BorderSide(
                color: Theme.of(context).primaryColor
                    .withOpacity(0.5)),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 10),
          ),
        ),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String filter;
  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
    final Map<String, Map<String, dynamic>> _copy = {
      'active': {
        'icon': Icons.check_circle_outline_rounded,
        'color': const Color(0xFF2E7D32),
        'title': 'No active requests',
        'sub': 'Requests that are in progress will appear here.',
      },
      'pending': {
        'icon': Icons.hourglass_empty_rounded,
        'color': const Color(0xFFE65100),
        'title': 'No pending requests',
        'sub': 'New requests waiting for a response will show here.',
      },
      'cancelled': {
        'icon': Icons.cancel_outlined,
        'color': const Color(0xFFC62828),
        'title': 'No closed requests',
        'sub': 'Cancelled or completed requests will appear here.',
      },
    };
    final c = _copy[filter]!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: (c['color'] as Color).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(c['icon'] as IconData,
                  size: 40, color: c['color'] as Color),
            ),
            const SizedBox(height: 20),
            Text(c['title'] as String,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(c['sub'] as String,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 13,
                    height: 1.5,
                    color: Theme.of(context).disabledColor)),
          ],
        ),
      ),
    );
  }
}

// ─── Skeleton list ────────────────────────────────────────────────────────────
class _SkeletonList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth < 600
            ? 1
            : constraints.maxWidth < 900
            ? 2
            : 3;

        if (cols == 1) {
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: 3,
            itemBuilder: (_, __) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _SkeletonCard(),
            ),
          );
        }

        const gap = 14.0;
        const hPad = 16.0;
        final itemW =
            (constraints.maxWidth - hPad * 2 - gap * (cols - 1)) / cols;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
          child: Wrap(
            spacing: gap,
            runSpacing: gap,
            children: List.generate(
              cols * 2, // 2 rows of skeleton cards
                  (_) => SizedBox(width: itemW, child: _SkeletonCard()),
            ),
          ),
        );
      },
    );
  }
}
// ─── Skeleton card ────────────────────────────────────────────────────────────
class _SkeletonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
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
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar + description
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _Shimmer(width: 56, height: 56, circle: true),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Shimmer(
                        width: double.infinity, height: 13, radius: 6),
                    SizedBox(height: 8),
                    _Shimmer(width: 160, height: 11, radius: 6),
                    SizedBox(height: 6),
                    _Shimmer(width: 120, height: 11, radius: 6),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
              height: 1,
              color: AppTheme.isLightTheme
                  ? Colors.grey.shade100
                  : Colors.white10),
          const SizedBox(height: 14),
          // Pills
          Row(children: const [
            _Shimmer(width: 100, height: 28, radius: 14),
            SizedBox(width: 8),
            _Shimmer(width: 100, height: 28, radius: 14),
          ]),
          const SizedBox(height: 14),
          // Day tiles
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
                7, (_) => _Shimmer(width: 32, height: 32, radius: 8)),
          ),
          const SizedBox(height: 14),
          // Button
          _Shimmer(width: double.infinity, height: 44, radius: 14),
        ],
      ),
    );
  }
}