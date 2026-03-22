// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, file_names

import 'dart:convert';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/More/payment_history.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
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
class MakePaymentScreen extends StatefulWidget {
  const MakePaymentScreen({super.key});

  @override
  State<MakePaymentScreen> createState() => _MakePaymentScreenState();
}

class _MakePaymentScreenState extends State<MakePaymentScreen> {
  bool _loadingPlans = true;
  // Tracks which plan index is currently processing payment
  int? _payingIndex;
  Map<String, dynamic>? _intentPaymentData;
  List<Map<String, dynamic>> _subscriptions = [];

  // Cache subscription status so we don't re-fetch per card rebuild
  Map<String, dynamic>? _cachedSubStatus;

  @override
  void initState() {
    super.initState();
    Stripe.publishableKey =
    'pk_test_51R8LS8P7qhVcR6RnOwFqdXLTdClB6Vw7hJKor7Ikdoa2qKSJSCQQnoA4oSvKz9SKP9O4uZxK4mI1Ri4dQno3lP1N00fxIqybb7';
    Stripe.instance.applySettings();
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([_fetchPlans(), _fetchSubStatus()]);
  }

  Future<void> _fetchPlans() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('subscription')
          .get();
      if (mounted) {
        setState(() {
          _subscriptions = snap.docs
              .map((d) => {
            'name': d['name'] ?? 'Plan',
            'amount': d['amount'] ?? 0,
          })
              .toList();
          _loadingPlans = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingPlans = false);
        _showSnack('Error loading plans: $e', isError: true);
      }
    }
  }

  Future<void> _fetchSubStatus() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(uid)
          .get();
      if (mounted) {
        setState(() => _cachedSubStatus = doc.data());
      }
    } catch (_) {}
  }

  // ── Payment flow ───────────────────────────────────────────────────────────
  Future<void> _handlePayment(int index, String name, int amount) async {
    setState(() => _payingIndex = index);
    try {
      await _paymentSheetInitialization(amount, 'GBP');
    } catch (e) {
      _showSnack('Payment error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _payingIndex = null);
    }
  }

  Future<void> _paymentSheetInitialization(int amount, String currency) async {
    try {
      _intentPaymentData = await _makeIntent(amount, currency);
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          allowsDelayedPaymentMethods: true,
          paymentIntentClientSecret: _intentPaymentData!['client_secret'],
          style: ThemeMode.light,
          merchantDisplayName: 'CareMate',
        ),
      );
      await _presentSheet(amount);
    } catch (e) {
      debugPrint('Sheet init error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _makeIntent(
      int amount, String currency) async {
    final userData = await _fetchUserData();
    final response = await http.post(
      Uri.parse('https://api.stripe.com/v1/payment_intents'),
      body: {
        'amount': amount.toString(),
        'currency': currency,
        'payment_method_types[]': 'card',
        'metadata[userId]': userData['userId'],
        'metadata[name]': userData['userName'],
        'metadata[email]': userData['userEmail'],
        'receipt_email': userData['userEmail'],
      },
      headers: {
        'Authorization':
        'Bearer sk_test_51R8LS8P7qhVcR6Rn1FUnuDR2oLP8vlDLhlwDMlDEY3xgxZtxIT5sVd8nTzFXexHscUjpSiQPthjrVMbQhwwrVhTL00VGwmMu0f',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
    );
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> _presentSheet(int amount) async {
    try {
      await Stripe.instance.presentPaymentSheet();

      final uid = FirebaseAuth.instance.currentUser!.uid;
      final userData = await _fetchUserData();
      final expireDate = DateTime.now().add(const Duration(days: 30));

      await FirebaseFirestore.instance
          .collection('Users')
          .doc(uid)
          .update({
        'userSubscription': userData['userSubscription'],
        'userSubscriptionExpireDate': Timestamp.fromDate(expireDate),
      });

      await _recordPayment(
        planName: userData['userSubscription'] ?? '',
        userId: uid,
        amountPaid: amount.toDouble(),
        expireDate: expireDate,
      );

      await _createNotification(
        userId: uid,
        note:
        'You subscribed to ${userData['userSubscription']} — expires ${DateFormat.yMMMd().format(expireDate)}',
        page: 'history',
      );

      // Refresh subscription status after successful payment
      await _fetchSubStatus();

      if (mounted) {
        _showSnack('Payment successful! 🎉');
      }
    } on StripeException catch (e) {
      if (e.error.code != FailureCode.Canceled) {
        _showSnack(
            e.error.localizedMessage ?? 'Payment failed',
            isError: true);
      }
    } catch (e) {
      _showSnack('Unexpected error occurred', isError: true);
      debugPrint('Payment error: $e');
    } finally {
      if (mounted) setState(() => _intentPaymentData = null);
    }
  }

  // ── Firebase helpers ───────────────────────────────────────────────────────
  Future<Map<String, dynamic>> _fetchUserData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('No user signed in');
    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .get();
    if (!doc.exists) throw Exception('User document not found');
    final d = doc.data()!;
    return {
      'userId': uid,
      'userName': d['fullName'],
      'userEmail': d['email'],
      'userSubscription': d['userSubscription'],
    };
  }

  Future<void> _recordPayment({
    required String planName,
    required String userId,
    required double amountPaid,
    required DateTime expireDate,
  }) async {
    await FirebaseFirestore.instance.collection('PaymentHistory').add({
      'planName': planName,
      'userId': userId,
      'amount': amountPaid,
      'paymentDate': Timestamp.now(),
      'subscriptionExpireDate': Timestamp.fromDate(expireDate),
    });
  }

  Future<void> _createNotification({
    required String userId,
    required String note,
    required String page,
  }) async {
    await FirebaseFirestore.instance.collection('notifications').add({
      'user_id': userId,
      'note': note,
      'page': page,
      'others': {},
      'created_at': Timestamp.now(),
      'seen': false,
    });
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white)),
      backgroundColor:
      isError ? const Color(0xFFC62828) : const Color(0xFF2E7D32),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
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
                  Text('Subscription',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                          const PaymentHistoryScreen()),
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white10
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Image.asset(ConstanceData.history,
                          height: 20),
                    ),
                  ),
                ],
              ),
            ),

            // ── Hero banner ──────────────────────────────────────
            _HeroBanner(primary: primary, isDark: isDark),

            const SizedBox(height: 8),

            // ── Plans list ───────────────────────────────────────
            Expanded(
              child: _loadingPlans
                  ? _PlansSkeleton(isDark: isDark)
                  : _subscriptions.isEmpty
                  ? _EmptyState(primary: primary)
                  : RefreshIndicator(
                onRefresh: _loadData,
                color: primary,
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                      16, 8, 16, safePad.bottom + 24),
                  itemCount: _subscriptions.length,
                  itemBuilder: (context, i) {
                    final sub = _subscriptions[i];
                    return _PlanCard(
                      index: i,
                      name: sub['name'] as String,
                      amount: sub['amount'] as int,
                      subStatus: _cachedSubStatus,
                      isPayingThis: _payingIndex == i,
                      isAnyPaying: _payingIndex != null,
                      primary: primary,
                      isDark: isDark,
                      screenW: screenW,
                      onPay: () => _handlePayment(
                          i,
                          sub['name'] as String,
                          sub['amount'] as int),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hero banner ──────────────────────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  final Color primary;
  final bool isDark;
  const _HeroBanner({required this.primary, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              primary.withOpacity(0.9),
              primary.withOpacity(0.6),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Unlock Full Access',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(
                    'Connect with caregivers, send requests, and message directly.',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 12,
                        height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.workspace_premium_rounded,
                  color: Colors.white, size: 32),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Plan card ────────────────────────────────────────────────────────────────
class _PlanCard extends StatelessWidget {
  final int index;
  final String name;
  final int amount;
  final Map<String, dynamic>? subStatus;
  final bool isPayingThis;
  final bool isAnyPaying;
  final Color primary;
  final bool isDark;
  final double screenW;
  final VoidCallback onPay;

  const _PlanCard({
    required this.index,
    required this.name,
    required this.amount,
    required this.subStatus,
    required this.isPayingThis,
    required this.isAnyPaying,
    required this.primary,
    required this.isDark,
    required this.screenW,
    required this.onPay,
  });

  // ── Resolve subscription state for this plan ───────────────────────────
  _PlanState _resolvePlanState() {
    if (subStatus == null) return _PlanState.available;

    final userSub =
    (subStatus!['userSubscription'] as String? ?? '').toLowerCase();
    final planLower = name.toLowerCase();

    // Not this plan
    if (userSub != planLower) return _PlanState.available;

    final expRaw = subStatus!['userSubscriptionExpireDate'];
    DateTime? expDate;
    if (expRaw is Timestamp) expDate = expRaw.toDate();
    if (expRaw is String) expDate = DateTime.tryParse(expRaw);

    if (expDate == null || expDate.isBefore(DateTime.now())) {
      return _PlanState.expired;
    }

    return _PlanState.active;
  }

  @override
  Widget build(BuildContext context) {
    final state = _resolvePlanState();
    final expRaw = subStatus?['userSubscriptionExpireDate'];
    DateTime? expDate;
    if (expRaw is Timestamp) expDate = expRaw.toDate();
    if (expRaw is String) expDate = DateTime.tryParse(expRaw);

    final isActive = state == _PlanState.active;

    // Feature list — you can customise per plan name if needed
    final features = [
      'Unlimited caregiver browsing',
      'Send & manage requests',
      'Direct messaging',
      'Priority support',
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: isActive
              ? Border.all(color: primary, width: 1.5)
              : Border.all(
              color: isDark
                  ? Colors.white12
                  : Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.transparent
                  : (isActive
                  ? primary.withOpacity(0.1)
                  : Colors.black.withOpacity(0.05)),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Card header ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isActive
                    ? primary.withOpacity(0.06)
                    : Colors.transparent,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  // Plan icon
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isActive
                          ? primary
                          : primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Icon(
                          Icons.workspace_premium_rounded,
                          color: isActive
                              ? Colors.white
                              : primary,
                          size: 24),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.end,
                          children: [
                            Text('£$amount',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                    fontSize: 20,
                                    fontWeight:
                                    FontWeight.bold,
                                    color: primary)),
                            const SizedBox(width: 4),
                            Padding(
                              padding: const EdgeInsets.only(
                                  bottom: 2),
                              child: Text('/month',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .disabledColor)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Status badge
                  if (isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('Active',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    )
                  else if (state == _PlanState.expired)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('Expired',
                          style: TextStyle(
                              color: Color(0xFFC62828),
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),

            Divider(
                height: 1,
                color: isDark
                    ? Colors.white10
                    : Colors.grey.shade100),

            // ── Features ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
              child: Column(
                children: features
                    .map((f) => Padding(
                  padding:
                  const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: isActive
                            ? primary
                            : Theme.of(context)
                            .disabledColor),
                    const SizedBox(width: 8),
                    Text(f,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                            fontSize: 12,
                            color: isActive
                                ? null
                                : Theme.of(context)
                                .disabledColor)),
                  ]),
                ))
                    .toList(),
              ),
            ),

            // ── Expiry info ───────────────────────────────────────
            if (isActive && expDate != null)
              Padding(
                padding:
                const EdgeInsets.fromLTRB(18, 0, 18, 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 14, color: primary),
                    const SizedBox(width: 8),
                    Text(
                        'Renews ${DateFormat.yMMMd().format(expDate)}',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: primary)),
                  ]),
                ),
              ),

            // ── CTA button ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: isActive
                    ? OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(
                      Icons.check_circle_rounded,
                      size: 18),
                  label: const Text('Current Plan',
                      style: TextStyle(
                          fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primary,
                    side: BorderSide(color: primary),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14)),
                  ),
                )
                    : FilledButton(
                  onPressed: isAnyPaying ? null : onPay,
                  style: FilledButton.styleFrom(
                    backgroundColor: isAnyPaying && !isPayingThis
                        ? Colors.grey.shade400
                        : primary,
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14)),
                  ),
                  child: isPayingThis
                      ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5))
                      : Text(
                      state == _PlanState.expired
                          ? 'Renew Plan'
                          : 'Subscribe Now',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _PlanState { available, active, expired }

// ─── Skeleton ─────────────────────────────────────────────────────────────────
class _PlansSkeleton extends StatelessWidget {
  final bool isDark;
  const _PlansSkeleton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: 2,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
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
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                _Shimmer(width: 48, height: 48, radius: 14),
                const SizedBox(width: 14),
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Shimmer(width: 100, height: 14, radius: 6),
                      const SizedBox(height: 6),
                      _Shimmer(width: 70, height: 20, radius: 6),
                    ]),
              ]),
              const SizedBox(height: 16),
              ...List.generate(
                  4,
                      (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(children: [
                      _Shimmer(width: 16, height: 16, radius: 8),
                      const SizedBox(width: 8),
                      _Shimmer(
                          width: 180, height: 12, radius: 6),
                    ]),
                  )),
              const SizedBox(height: 8),
              _Shimmer(
                  width: double.infinity, height: 48, radius: 14),
            ],
          ),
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
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.workspace_premium_outlined,
                  size: 40, color: primary),
            ),
            const SizedBox(height: 16),
            Text('No Plans Available',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Check back soon for subscription plans.',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 13,
                    color: Theme.of(context).disabledColor)),
          ],
        ),
      ),
    );
  }
}