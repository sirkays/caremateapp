// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:caremate/More/payment_history.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

// ─── Notification type config ─────────────────────────────────────────────────
class _NotifConfig {
  final IconData icon;
  final Color color;
  const _NotifConfig(this.icon, this.color);
}

_NotifConfig _configFor(String page) {
  switch (page) {
    case 'manage_request':
      return const _NotifConfig(
          Icons.assignment_outlined, Color(0xFF53C4FE));
    case 'history':
      return const _NotifConfig(
          Icons.receipt_long_outlined, Color(0xFF4CAF50));
    default:
      return const _NotifConfig(
          Icons.notifications_outlined, Color(0xFFFA9F42));
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────
class NotificationApplicationScreen extends StatefulWidget {
  const NotificationApplicationScreen({super.key});

  @override
  State<NotificationApplicationScreen> createState() =>
      _NotificationApplicationScreenState();
}

class _NotificationApplicationScreenState
    extends State<NotificationApplicationScreen> {
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _markAllSeen();
  }

  Future<void> _markAllSeen() async {
    if (_uid == null) return;
    final snap = await FirebaseFirestore.instance
        .collection('notifications')
        .where('user_id', isEqualTo: _uid)
        .where('seen', isEqualTo: false)
        .get();
    // Batch write for efficiency
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'seen': true});
    }
    await batch.commit();
  }

  Future<void> _clearAll() async {
    if (_uid == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear all notifications?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
            'This will permanently delete all your notifications.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel',
                style: TextStyle(color: Colors.grey.shade500)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final snap = await FirebaseFirestore.instance
        .collection('notifications')
        .where('user_id', isEqualTo: _uid)
        .get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  void _navigate(String page, Map others) {
    if (page == 'manage_request') {
      final rid = others['receiverUid'] as String? ??
          others['requestId'] as String?;
      if (rid != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => RequestManagerScreen(requestId: rid)),
        );
      }
    } else if (page == 'history') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaymentHistoryScreen()),
      );
    }
  }

  String _relativeTime(Timestamp? ts) {
    if (ts == null) return '';
    final now = DateTime.now();
    final dt = ts.toDate();
    final diff = now.difference(dt);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';

    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    final safePad = MediaQuery.of(context).padding;
    final screenW = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ── App bar ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 12),
              child: Row(
                children: [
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
                  ),
                  const Spacer(),
                  Text('Notifications',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const Spacer(),
                  // Clear all button
                  InkWell(
                    onTap: _clearAll,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white10
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.delete_sweep_outlined,
                          size: 20,
                          color: Theme.of(context).disabledColor),
                    ),
                  ),
                ],
              ),
            ),

            // ── Stream ───────────────────────────────────────────
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('notifications')
                    .where('user_id', isEqualTo: _uid ?? '')
                    .orderBy('created_at', descending: true)
                    .snapshots(),
                builder: (context, snap) {
                  // Loading
                  if (snap.connectionState ==
                      ConnectionState.waiting &&
                      !snap.hasData) {
                    return _NotificationsSkeleton(
                        isDark: isDark, screenW: screenW);
                  }

                  // Empty
                  if (!snap.hasData ||
                      snap.data!.docs.isEmpty) {
                    return _EmptyState(primary: primary);
                  }

                  final docs = snap.data!.docs;

                  // Group by date label
                  final groups = _groupByDate(docs);

                  return Center(
                    child: ConstrainedBox(
                      constraints:
                      const BoxConstraints(maxWidth: 640),
                      child: ListView.builder(
                        padding: EdgeInsets.fromLTRB(
                            16, 4, 16, safePad.bottom + 24),
                        itemCount: _countItems(groups),
                        itemBuilder: (_, i) =>
                            _buildGroupedItem(
                                i, groups, isDark, primary),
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

  // ── Grouping helpers ───────────────────────────────────────────────────────
  List<_NotifGroup> _groupByDate(List<QueryDocumentSnapshot> docs) {
    final groups = <String, List<QueryDocumentSnapshot>>{};
    for (final doc in docs) {
      final ts = (doc.data() as Map)['created_at'] as Timestamp?;
      final label = _dateLabel(ts);
      groups.putIfAbsent(label, () => []).add(doc);
    }
    return groups.entries
        .map((e) => _NotifGroup(e.key, e.value))
        .toList();
  }

  String _dateLabel(Timestamp? ts) {
    if (ts == null) return 'Earlier';
    final now = DateTime.now();
    final dt = ts.toDate();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(dt.year, dt.month, dt.day))
        .inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return 'This week';
    return 'Earlier';
  }

  int _countItems(List<_NotifGroup> groups) {
    int count = 0;
    for (final g in groups) {
      count += 1 + g.docs.length; // header + items
    }
    return count;
  }

  Widget _buildGroupedItem(int flatIndex,
      List<_NotifGroup> groups, bool isDark, Color primary) {
    int cursor = 0;
    for (final group in groups) {
      if (flatIndex == cursor) {
        // Group header
        return _GroupHeader(label: group.label);
      }
      cursor++;
      for (final doc in group.docs) {
        if (flatIndex == cursor) {
          final data = doc.data() as Map<String, dynamic>;
          return _NotifCard(
            note: data['note'] ?? '',
            time: _relativeTime(data['created_at'] as Timestamp?),
            page: data['page'] ?? '',
            others: (data['others'] as Map?)
                ?.cast<String, dynamic>() ??
                {},
            seen: data['seen'] == true,
            isDark: isDark,
            primary: primary,
            onTap: () => _navigate(
                data['page'] ?? '',
                (data['others'] as Map?)
                    ?.cast<String, dynamic>() ??
                    {}),
          );
        }
        cursor++;
      }
    }
    return const SizedBox.shrink();
  }
}

// ─── Data model ───────────────────────────────────────────────────────────────
class _NotifGroup {
  final String label;
  final List<QueryDocumentSnapshot> docs;
  const _NotifGroup(this.label, this.docs);
}

// ─── Group header ─────────────────────────────────────────────────────────────
class _GroupHeader extends StatelessWidget {
  final String label;
  const _GroupHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(label,
          style: Theme.of(context).textTheme.displayLarge!.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).disabledColor,
              letterSpacing: 0.4)),
    );
  }
}

// ─── Notification card ────────────────────────────────────────────────────────
class _NotifCard extends StatelessWidget {
  final String note;
  final String time;
  final String page;
  final Map<String, dynamic> others;
  final bool seen;
  final bool isDark;
  final Color primary;
  final VoidCallback onTap;

  const _NotifCard({
    required this.note,
    required this.time,
    required this.page,
    required this.others,
    required this.seen,
    required this.isDark,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cfg = _configFor(page);
    final tappable = page == 'manage_request' || page == 'history';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: tappable ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: seen
                ? Theme.of(context).cardColor
                : (isDark
                ? cfg.color.withOpacity(0.08)
                : cfg.color.withOpacity(0.06)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: seen
                  ? (isDark ? Colors.white10 : Colors.grey.shade100)
                  : cfg.color.withOpacity(0.25),
              width: 1,
            ),
            boxShadow: seen
                ? [
              BoxShadow(
                color: isDark
                    ? Colors.transparent
                    : Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ]
                : [
              BoxShadow(
                color: cfg.color.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon badge
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cfg.color.withOpacity(seen ? 0.1 : 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child:
                Icon(cfg.icon, color: cfg.color, size: 20),
              ),
              const SizedBox(width: 12),

              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note,
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(
                        fontSize: 13,
                        fontWeight: seen
                            ? FontWeight.normal
                            : FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 11,
                            color:
                            Theme.of(context).disabledColor),
                        const SizedBox(width: 4),
                        Text(time,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 11,
                                color: Theme.of(context)
                                    .disabledColor)),
                        if (tappable) ...[
                          const Spacer(),
                          // Row(children: [
                          //   Text('View',
                          //       style: TextStyle(
                          //           fontSize: 11,
                          //           color: cfg.color,
                          //           fontWeight:
                          //           FontWeight.bold)),
                          //   const SizedBox(width: 2),
                          //   Icon(Icons.arrow_forward_ios_rounded,
                          //       size: 10, color: cfg.color),
                          // ]),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Unread dot
              if (!seen) ...[
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: cfg.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Skeleton ─────────────────────────────────────────────────────────────────
class _NotificationsSkeleton extends StatelessWidget {
  final bool isDark;
  final double screenW;
  const _NotificationsSkeleton(
      {required this.isDark, required this.screenW});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: 6,
          itemBuilder: (_, i) {
            if (i == 0 || i == 3) {
              return Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                child: _Shimmer(width: 60, height: 12, radius: 6),
              );
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Shimmer(width: 40, height: 40, radius: 12),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          _Shimmer(
                              width: double.infinity,
                              height: 13,
                              radius: 6),
                          const SizedBox(height: 6),
                          _Shimmer(
                              width: screenW * 0.4,
                              height: 13,
                              radius: 6),
                          const SizedBox(height: 8),
                          _Shimmer(
                              width: 80, height: 11, radius: 5),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final Color primary;
  const _EmptyState({required this.primary});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.notifications_none_rounded,
                  size: 40, color: primary),
            ),
            const SizedBox(height: 20),
            Text('All caught up!',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'You have no notifications right now. We\'ll let you know when something new arrives.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(
                  fontSize: 13,
                  height: 1.5,
                  color: Theme.of(context).disabledColor),
            ),
          ],
        ),
      ),
    );
  }
}