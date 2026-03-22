// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ─── Shimmer ──────────────────────────────────────────────────────────────────
class _Shimmer extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  const _Shimmer(
      {required this.width, required this.height, this.radius = 8});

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
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────
class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({Key? key}) : super(key: key);

  @override
  State<PaymentHistoryScreen> createState() =>
      _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  static const int _limit = 10;
  bool _hasMore = true;
  bool _isLoading = false;
  DocumentSnapshot? _lastDoc;
  final List<DocumentSnapshot> _docs = [];

  // Aggregates
  double _totalSpent = 0;
  int _totalPayments = 0;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    if (!_hasMore || _isLoading || _uid == null) return;
    setState(() => _isLoading = true);

    Query q = FirebaseFirestore.instance
        .collection('PaymentHistory')
        .where('userId', isEqualTo: _uid)
        .orderBy('paymentDate', descending: true)
        .limit(_limit);

    if (_lastDoc != null) q = q.startAfterDocument(_lastDoc!);

    final snap = await q.get();

    if (snap.docs.length < _limit) _hasMore = false;
    if (snap.docs.isNotEmpty) {
      _lastDoc = snap.docs.last;
      _docs.addAll(snap.docs);
      // Recompute aggregates
      _totalSpent = _docs.fold(0, (sum, d) {
        final data = d.data() as Map<String, dynamic>;
        return sum + ((data['amount'] as num?) ?? 0).toDouble();
      });
      _totalPayments = _docs.length;
    }

    if (mounted) setState(() => _isLoading = false);
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    final safePad = MediaQuery.of(context).padding;
    final screenW = MediaQuery.of(context).size.width;

    if (_uid == null) {
      return Scaffold(
        body: Center(
          child: Text('No user logged in',
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(fontSize: 14)),
        ),
      );
    }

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
                  Text('Payment History',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const Spacer(),
                  const SizedBox(width: 38),
                ],
              ),
            ),

            // ── List ─────────────────────────────────────────────
            Expanded(
              child: _docs.isEmpty && _isLoading
                  ? _HistorySkeleton(isDark: isDark, screenW: screenW)
                  : _docs.isEmpty
                  ? _EmptyState(primary: primary)
                  : RefreshIndicator(
                onRefresh: () async {
                  setState(() {
                    _docs.clear();
                    _lastDoc = null;
                    _hasMore = true;
                    _totalSpent = 0;
                    _totalPayments = 0;
                  });
                  await _fetch();
                },
                color: primary,
                child: CustomScrollView(
                  slivers: [
                    // ── Summary card ─────────────────
                    SliverToBoxAdapter(
                      child: _SummaryCard(
                        totalSpent: _totalSpent,
                        totalPayments: _totalPayments,
                        primary: primary,
                        isDark: isDark,
                      ),
                    ),

                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                          16, 8, 16, 0),
                      sliver: screenW < 600
                          ? SliverList(
                        delegate:
                        SliverChildBuilderDelegate(
                              (_, i) => _buildItem(
                              i,
                              isDark,
                              primary,
                              screenW),
                          childCount: _docs.length +
                              (_hasMore ? 1 : 0),
                        ),
                      )
                          : SliverGrid(
                        gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                          screenW < 900 ? 2 : 3,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 1.55,
                        ),
                        delegate:
                        SliverChildBuilderDelegate(
                              (_, i) => _buildItem(
                              i,
                              isDark,
                              primary,
                              screenW),
                          childCount: _docs.length +
                              (_hasMore ? 1 : 0),
                        ),
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: SizedBox(
                          height: safePad.bottom + 32),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(
      int i, bool isDark, Color primary, double screenW) {
    // Load more trigger
    if (i == _docs.length) {
      return Padding(
        padding: EdgeInsets.symmetric(
            vertical: 16,
            horizontal: screenW < 600 ? 0 : 60),
        child: _isLoading
            ? Center(
            child: CircularProgressIndicator(color: primary))
            : OutlinedButton.icon(
          onPressed: _fetch,
          icon: const Icon(Icons.expand_more_rounded,
              size: 18),
          label: const Text('Load More',
              style:
              TextStyle(fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            foregroundColor: primary,
            side: BorderSide(
                color: primary.withOpacity(0.4)),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 12),
          ),
        ),
      );
    }

    final data = _docs[i].data() as Map<String, dynamic>;
    return _PaymentCard(
        data: data, isDark: isDark, primary: primary);
  }
}

// ─── Summary card ─────────────────────────────────────────────────────────────
class _SummaryCard extends StatelessWidget {
  final double totalSpent;
  final int totalPayments;
  final Color primary;
  final bool isDark;

  const _SummaryCard({
    required this.totalSpent,
    required this.totalPayments,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              primary.withOpacity(0.9),
              primary.withOpacity(0.65),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Spent',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    '£${totalSpent.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 48,
              color: Colors.white.withOpacity(0.25),
              margin: const EdgeInsets.symmetric(horizontal: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text('Payments',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  '$totalPayments',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Payment card ─────────────────────────────────────────────────────────────
class _PaymentCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isDark;
  final Color primary;

  const _PaymentCard({
    required this.data,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final planName = data['planName'] as String? ?? 'Unknown Plan';
    final amount = (data['amount'] as num?)?.toDouble() ?? 0;
    final payTs = data['paymentDate'] as Timestamp?;
    final expTs = data['subscriptionExpireDate'] as Timestamp?;
    final payDate = payTs?.toDate() ?? DateTime.now();
    final expDate = expTs?.toDate();
    final isExpired = expDate != null && expDate.isBefore(DateTime.now());

    final fmtPay = DateFormat('MMM d, yyyy · h:mm a').format(payDate);
    final fmtExp = expDate != null
        ? DateFormat('MMM d, yyyy').format(expDate)
        : '—';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.transparent
                  : Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header row ───────────────────────────────────
              Row(
                children: [
                  // Plan icon
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                        Icons.workspace_premium_rounded,
                        color: primary,
                        size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          planName,
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(fmtPay,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 11,
                                color: Theme.of(context)
                                    .disabledColor)),
                      ],
                    ),
                  ),
                  // Amount badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '£${amount.toStringAsFixed(2)}',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primary),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Divider(
                  height: 1,
                  color: isDark
                      ? Colors.white10
                      : Colors.grey.shade100),
              const SizedBox(height: 12),

              // ── Expiry row ───────────────────────────────────
              Row(
                children: [
                  Icon(
                      isExpired
                          ? Icons.cancel_outlined
                          : Icons.verified_outlined,
                      size: 14,
                      color: isExpired
                          ? const Color(0xFFC62828)
                          : const Color(0xFF2E7D32)),
                  const SizedBox(width: 6),
                  Text(
                    isExpired
                        ? 'Expired $fmtExp'
                        : 'Expires $fmtExp',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isExpired
                          ? const Color(0xFFC62828)
                          : const Color(0xFF2E7D32),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isExpired
                          ? const Color(0xFFFFEBEE)
                          : const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isExpired ? 'Expired' : 'Active',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isExpired
                              ? const Color(0xFFC62828)
                              : const Color(0xFF2E7D32)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Skeleton ─────────────────────────────────────────────────────────────────
class _HistorySkeleton extends StatelessWidget {
  final bool isDark;
  final double screenW;
  const _HistorySkeleton(
      {required this.isDark, required this.screenW});

  @override
  Widget build(BuildContext context) {
    Widget card = Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              _Shimmer(width: 40, height: 40, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Shimmer(
                          width: double.infinity,
                          height: 13,
                          radius: 6),
                      const SizedBox(height: 6),
                      _Shimmer(width: 130, height: 11, radius: 5),
                    ]),
              ),
              const SizedBox(width: 12),
              _Shimmer(width: 60, height: 32, radius: 12),
            ]),
            const SizedBox(height: 14),
            Divider(
                height: 1,
                color: isDark
                    ? Colors.white10
                    : Colors.grey.shade100),
            const SizedBox(height: 12),
            _Shimmer(width: 160, height: 11, radius: 5),
          ],
        ),
      ),
    );

    if (screenW < 600) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: List.generate(4, (_) => card),
      );
    }

    final cols = screenW < 900 ? 2 : 3;
    const gap = 14.0;
    const hPad = 16.0;
    final itemW =
        (screenW - hPad * 2 - gap * (cols - 1)) / cols;

    return SingleChildScrollView(
      padding:
      const EdgeInsets.fromLTRB(hPad, 8, hPad, 24),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: List.generate(
            cols * 2, (_) => SizedBox(width: itemW, child: card)),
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
              child: Icon(Icons.receipt_long_outlined,
                  size: 40, color: primary),
            ),
            const SizedBox(height: 20),
            Text('No Payments Yet',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'Your subscription payment records will appear here once you subscribe.',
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