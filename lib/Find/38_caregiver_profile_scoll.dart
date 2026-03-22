// ignore_for_file: prefer_const_constructors, use_build_context_synchronously, prefer_const_literals_to_create_immutables, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/create_request.dart';
import 'package:caremate/Find/request_status.dart';
import 'package:caremate/More/make_payment.dart';
import 'package:caremate/messages/chat_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// Shimmer helper — reusable animated placeholder
// ─────────────────────────────────────────────
class _ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const _ShimmerBox({
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 0.9).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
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
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Full skeleton that mirrors the real layout
// ─────────────────────────────────────────────
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _buildBottomSkeleton(context, screenWidth),
      body: Stack(
        children: [
          // ── Hero image placeholder ──
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.35,
            child: _ShimmerBox(
              width: double.infinity,
              height: screenHeight * 0.35,
              borderRadius: 0,
            ),
          ),

          // ── Back button placeholder ──
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: _ShimmerBox(width: 38, height: 38, borderRadius: 19),
          ),

          // ── Content card ──
          Positioned(
            top: screenHeight * 0.30,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tabs
                    Row(
                      children: [
                        _ShimmerBox(width: 70, height: 14, borderRadius: 6),
                        const SizedBox(width: 25),
                        _ShimmerBox(width: 60, height: 14, borderRadius: 6),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _ShimmerBox(
                        width: 70, height: 2, borderRadius: 2), // tab underline
                    const SizedBox(height: 25),

                    // "About me" section
                    _ShimmerBox(width: 100, height: 16, borderRadius: 6),
                    const SizedBox(height: 12),
                    _ShimmerBox(
                        width: screenWidth - 40, height: 12, borderRadius: 6),
                    const SizedBox(height: 8),
                    _ShimmerBox(
                        width: screenWidth - 80, height: 12, borderRadius: 6),
                    const SizedBox(height: 8),
                    _ShimmerBox(
                        width: screenWidth - 60, height: 12, borderRadius: 6),
                    const SizedBox(height: 8),
                    _ShimmerBox(
                        width: (screenWidth - 40) * 0.7,
                        height: 12,
                        borderRadius: 6),
                    const SizedBox(height: 25),

                    Divider(color: Colors.grey.withOpacity(0.2)),
                    const SizedBox(height: 20),

                    // "Special Experience" section
                    _ShimmerBox(width: 150, height: 16, borderRadius: 6),
                    const SizedBox(height: 15),
                    ..._skillSkeletonRows(screenWidth),

                    const SizedBox(height: 20),
                    Divider(color: Colors.grey.withOpacity(0.2)),
                    const SizedBox(height: 20),

                    // "Trust and Safety" section
                    _ShimmerBox(width: 130, height: 16, borderRadius: 6),
                    const SizedBox(height: 15),
                    ..._badgeSkeletonRows(),

                    const SizedBox(height: 20),
                    Divider(color: Colors.grey.withOpacity(0.2)),
                    const SizedBox(height: 20),

                    // "Education" section
                    _ShimmerBox(width: 100, height: 16, borderRadius: 6),
                    const SizedBox(height: 12),
                    _ShimmerBox(
                        width: screenWidth * 0.55, height: 12, borderRadius: 6),
                    const SizedBox(height: 8),
                    _ShimmerBox(
                        width: screenWidth * 0.65, height: 12, borderRadius: 6),
                    const SizedBox(height: 8),
                    _ShimmerBox(
                        width: screenWidth * 0.35, height: 12, borderRadius: 6),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _skillSkeletonRows(double screenWidth) {
    return List.generate(
      3,
          (i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            const _ShimmerBox(width: 16, height: 16, borderRadius: 8),
            const SizedBox(width: 10),
            _ShimmerBox(
                width: screenWidth * (0.4 + i * 0.08), height: 12, borderRadius: 6),
          ],
        ),
      ),
    );
  }

  List<Widget> _badgeSkeletonRows() {
    return List.generate(
      2,
          (_) => Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Row(
          children: [
            const _ShimmerBox(width: 40, height: 40, borderRadius: 8),
            const SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _ShimmerBox(width: 120, height: 12, borderRadius: 6),
                SizedBox(height: 6),
                _ShimmerBox(width: 70, height: 10, borderRadius: 6),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSkeleton(BuildContext context, double screenWidth) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 15,
        bottom: MediaQuery.of(context).padding.bottom + 15,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: AppTheme.isLightTheme
                ? Colors.black12
                : Colors.transparent,
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Rating row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _ShimmerBox(width: 18, height: 18, borderRadius: 4),
              SizedBox(width: 8),
              _ShimmerBox(width: 30, height: 14, borderRadius: 6),
              SizedBox(width: 8),
              _ShimmerBox(width: 90, height: 14, borderRadius: 6),
            ],
          ),
          const SizedBox(height: 15),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: _ShimmerBox(
                    width: double.infinity, height: 45, borderRadius: 15),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: _ShimmerBox(
                    width: double.infinity, height: 45, borderRadius: 15),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Main screen
// ─────────────────────────────────────────────
class CaregiverProfileScollScreen extends StatefulWidget {
  final String receiverUid;

  const CaregiverProfileScollScreen({super.key, required this.receiverUid});

  @override
  State<CaregiverProfileScollScreen> createState() =>
      _CaregiverProfileScollScreenState();
}

class _CaregiverProfileScollScreenState
    extends State<CaregiverProfileScollScreen> {
  int pageNumber = 0;
  User? currentUser = FirebaseAuth.instance.currentUser;
  bool _isCaregiver = false;
  String _username = "";
  String _email = "";
  String? requestId;
  bool isSubscriptionExpired = false;

  // ── NEW: tracks whether initial data is ready ──
  bool _isPageLoading = true;

  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _initPage();
  }

  /// Runs both async calls in parallel and marks the page ready once done.
  Future<void> _initPage() async {
    await Future.wait([
      _checkCaregiverStatus(),
      _checkExistingRequest(),
    ]);
    if (mounted) setState(() => _isPageLoading = false);
  }

  Future<void> _checkExistingRequest() async {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    QuerySnapshot requestSnapshot = await FirebaseFirestore.instance
        .collection('requests')
        .where('senderUid', isEqualTo: currentUserId)
        .where('receiverUid', isEqualTo: widget.receiverUid)
        .limit(1)
        .get();

    if (requestSnapshot.docs.isNotEmpty) {
      if (mounted) setState(() => requestId = requestSnapshot.docs.first.id);
    }
  }

  Future<void> _checkCaregiverStatus() async {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('caregiver-info')
        .doc(currentUserId)
        .get();

    if (mounted) {
      setState(() {
        _isCaregiver = doc.exists;
        if (_isCaregiver) {
          var snapshot = doc.data() as Map<String, dynamic>;
          _username = snapshot['fullName'] ?? '';
          _email = snapshot['email'] ?? '';
        }
      });
    }
  }

  Future<bool> checkIfSubscriptionExpired() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return true;

    final userDoc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get();

    if (!userDoc.exists ||
        !userDoc.data()!.containsKey('userSubscriptionExpireDate')) {
      return true;
    }

    final expiryTimestamp = userDoc['userSubscriptionExpireDate'];
    if (expiryTimestamp == null) return true;

    DateTime expiryDate = expiryTimestamp.toDate();
    return expiryDate.isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    // ── Show skeleton until data is ready ──
    if (_isPageLoading) return const _ProfileSkeleton();

    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: _buildBottomNavigationBar(),
      body: Stack(
        children: [
          // Fixed Image Header
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.35,
            child: FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance
                  .collection('Users')
                  .doc(widget.receiverUid)
                  .get(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return _ShimmerBox(
                    width: double.infinity,
                    height: screenHeight * 0.35,
                    borderRadius: 0,
                  );
                }

                String? url;
                if (snap.hasData && snap.data!.exists) {
                  url = (snap.data!.data()
                  as Map<String, dynamic>)['profileImageUrl'] as String?;
                }

                if (url != null && url.isNotEmpty) {
                  return Image.network(url, fit: BoxFit.cover);
                } else {
                  return Image.asset(ConstanceData.e03, fit: BoxFit.cover);
                }
              },
            ),
          ),

          // Back Button
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                    color: Colors.black26, shape: BoxShape.circle),
                child: Image.asset(
                  AppTheme.isLightTheme
                      ? ConstanceData.h31
                      : ConstanceData.dh31,
                  height: 20,
                ),
              ),
            ),
          ),

          // Main Content Container
          Positioned(
            top: screenHeight * 0.30,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 15),
                  // Tabs
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildTabButton("SUMMARY", 0),
                        const SizedBox(width: 20),
                        _buildTabButton("REVIEWS", 2),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Page View
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (value) =>
                          setState(() => pageNumber = value),
                      children: [
                        onBoardin1(),
                        onBoardin3(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int pageIndex) {
    bool isSelected = pageNumber == pageIndex;
    return InkWell(
      onTap: () {
        setState(() {
          _pageController.jumpToPage(pageIndex);
          pageNumber = pageIndex;
        });
      },
      child: Column(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
              fontSize: 12,
              fontWeight:
              isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).disabledColor,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            height: 2,
            width: 40,
            color: isSelected
                ? Theme.of(context).primaryColor
                : Colors.transparent,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 15,
        bottom: MediaQuery.of(context).padding.bottom + 15,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: AppTheme.isLightTheme
                ? Colors.black12
                : Colors.transparent,
            blurRadius: 10,
            offset: const Offset(0, -5),
          )
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildBottomRatingStream(),
          const SizedBox(height: 15),
          if (!_isCaregiver)
            FutureBuilder<bool>(
              future: checkIfSubscriptionExpired(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ShimmerBox(
                                width: double.infinity,
                                height: 45,
                                borderRadius: 15),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _ShimmerBox(
                                width: double.infinity,
                                height: 45,
                                borderRadius: 15),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                bool isSubscriptionExpired = snapshot.data ?? true;

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Row(
                      children: [
                        if (isSubscriptionExpired)
                          Expanded(
                            child: _buildActionButton(
                              "Subscribe",
                                  () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => MakePaymentScreen()),
                              ),
                            ),
                          )
                        else ...[
                          Expanded(
                            child: _buildActionButton(
                              requestId != null
                                  ? "Manage Request"
                                  : "Send Request",
                                  () {
                                if (requestId != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => RequestManagerScreen(
                                          requestId: requestId!),
                                    ),
                                  );
                                } else {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          RequestinterviewStep1PlanScreen(
                                              receiverUid: widget.receiverUid),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: _buildActionButton(
                              "Chat",
                                  () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MessagesChatScreenAlt(
                                    fullName: _username,
                                    receiverEmail: _email,
                                    receiverID: widget.receiverUid,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 45,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                text,
                style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomRatingStream() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_feedback')
          .where('caregiver_uid', isEqualTo: widget.receiverUid)
          .snapshots(),
      builder: (context, snapshot) {
        int totalRemarks =
        snapshot.hasData ? snapshot.data!.docs.length : 0;
        double averageRating = 0.0;

        if (totalRemarks > 0) {
          double totalRating = 0.0;
          for (var doc in snapshot.data!.docs) {
            var data = doc.data() as Map<String, dynamic>;
            if (data.containsKey('rating')) {
              totalRating += (data['rating'] as num).toDouble();
            }
          }
          averageRating = totalRating / totalRemarks;
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(ConstanceData.h16, height: 18),
            const SizedBox(width: 5),
            Text(
              averageRating.toStringAsFixed(1),
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 14, fontWeight: FontWeight.bold),
            ),
            Text(
              " ( $totalRemarks reviews)",
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 14,
                  color: Theme.of(context).disabledColor),
            ),
          ],
        );
      },
    );
  }

  // ─── TAB 1: SUMMARY ───
  Widget onBoardin1() {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(widget.receiverUid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildSummaryContentSkeleton();
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text("No data found"));
        }

        var data = snapshot.data!.data() as Map<String, dynamic>;

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          children: [
            Text("About me",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(
              data["userInfo"]["aboutYou"] ?? "No description available",
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            Text("Special Experience",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            ...List.generate(
              (data['userProfessional']['skill'] as List?)?.length ?? 0,
                  (index) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle,
                        size: 16,
                        color: Theme.of(context).primaryColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        data['userProfessional']['skill']?[index]['name'] ??
                            "N/A",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if ((data['checks']?['background'] ?? '0') == '1' ||
                (data['checks']?['vehicle'] ?? '0') == '1' ||
                (data['checks']?['first_aid'] ?? '0') == '1' ||
                (data['checks']?['cpr'] ?? '0') == '1') ...[
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 20),
              Text("Trust and Safety",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
            ],
            if ((data['checks']?['background'] ?? '0') == '1')
              sem(ConstanceData.a25, "Background Check"),
            if ((data['checks']?['vehicle'] ?? '0') == '1')
              sem(ConstanceData.a36, "Vehicle records check"),
            if ((data['checks']?['first_aid'] ?? '0') == '1')
              sem(ConstanceData.a37, "First aid certification"),
            if ((data['checks']?['cpr'] ?? '0') == '1')
              sem(ConstanceData.a38, "CPR certification"),
            const Divider(),
            const SizedBox(height: 20),
            Text("Education",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Course: ${data["userEducation"]["course"] ?? 'N/A'}",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 12)),
            const SizedBox(height: 5),
            Text(
                "University: ${data["userEducation"]["university"] ?? 'N/A'}",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 12)),
            const SizedBox(height: 5),
            Text("Year: ${data["userEducation"]["year"] ?? 'N/A'}",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 12)),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 20),
            Text("Languages",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(
              data["otherInfoData"]["languagesSpoken"] ??
                  "No languages listed",
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(fontSize: 12),
            ),
            const SizedBox(height: 40),
          ],
        );
      },
    );
  }

  /// Inline skeleton for the Summary tab content area
  Widget _buildSummaryContentSkeleton() {
    final w = MediaQuery.of(context).size.width - 40;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _ShimmerBox(width: 90, height: 16, borderRadius: 6),
        const SizedBox(height: 12),
        _ShimmerBox(width: w, height: 12, borderRadius: 6),
        const SizedBox(height: 8),
        _ShimmerBox(width: w * 0.85, height: 12, borderRadius: 6),
        const SizedBox(height: 8),
        _ShimmerBox(width: w * 0.9, height: 12, borderRadius: 6),
        const SizedBox(height: 8),
        _ShimmerBox(width: w * 0.6, height: 12, borderRadius: 6),
        const SizedBox(height: 25),
        Divider(color: Colors.grey.withOpacity(0.2)),
        const SizedBox(height: 20),
        _ShimmerBox(width: 150, height: 16, borderRadius: 6),
        const SizedBox(height: 15),
        ...List.generate(
          3,
              (i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              const _ShimmerBox(width: 16, height: 16, borderRadius: 8),
              const SizedBox(width: 10),
              _ShimmerBox(
                  width: w * (0.45 + i * 0.07), height: 12, borderRadius: 6),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        Divider(color: Colors.grey.withOpacity(0.2)),
        const SizedBox(height: 20),
        _ShimmerBox(width: 110, height: 16, borderRadius: 6),
        const SizedBox(height: 15),
        ...List.generate(
          2,
              (_) => Padding(
            padding: const EdgeInsets.only(bottom: 15),
            child: Row(children: [
              const _ShimmerBox(width: 40, height: 40, borderRadius: 8),
              const SizedBox(width: 15),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                _ShimmerBox(width: 120, height: 12, borderRadius: 6),
                SizedBox(height: 6),
                _ShimmerBox(width: 70, height: 10, borderRadius: 6),
              ]),
            ]),
          ),
        ),
      ],
    );
  }

  // ─── TAB 2: REVIEWS ───
  Widget onBoardin3() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Reviews",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
            _buildBottomRatingStream(),
          ],
        ),
        const SizedBox(height: 25),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('user_feedback')
              .where('caregiver_uid', isEqualTo: widget.receiverUid)
              .orderBy('created_at', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildReviewsSkeleton();
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text("No reviews available.",
                      style: TextStyle(color: Colors.grey)),
                ),
              );
            }

            var remarks = snapshot.data!.docs;

            return ListView.separated(
              itemCount: remarks.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (context, index) =>
              const Divider(height: 30),
              itemBuilder: (context, index) {
                var remarkData =
                remarks[index].data() as Map<String, dynamic>;
                return com3(
                  ConstanceData.a48,
                  remarkData['fullName'] ?? "Anonymous",
                  (remarkData['rating'] ?? 0.0).toString(),
                  (remarkData['created_at'] as Timestamp)
                      .toDate()
                      .toString()
                      .split(' ')[0],
                  remarkData['remark'] ?? "No remark",
                );
              },
            );
          },
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  /// Skeleton for the Reviews tab
  Widget _buildReviewsSkeleton() {
    final w = MediaQuery.of(context).size.width - 40;
    return Column(
      children: List.generate(
        3,
            (i) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    const _ShimmerBox(width: 45, height: 45, borderRadius: 22),
                    const SizedBox(width: 15),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _ShimmerBox(
                          width: w * 0.3, height: 13, borderRadius: 6),
                      const SizedBox(height: 6),
                      _ShimmerBox(
                          width: w * 0.18, height: 11, borderRadius: 6),
                    ]),
                  ]),
                  _ShimmerBox(width: 70, height: 12, borderRadius: 6),
                ],
              ),
              const SizedBox(height: 12),
              _ShimmerBox(width: w, height: 12, borderRadius: 6),
              const SizedBox(height: 7),
              _ShimmerBox(width: w * 0.75, height: 12, borderRadius: 6),
              if (i < 2) const Divider(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Helper Widgets ───

  Widget sem(String img, String tex) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Image.asset(img, height: 40),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tex,
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(
                      fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text("Completed",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(
                      fontSize: 10,
                      color: Theme.of(context).disabledColor)),
            ],
          )
        ],
      ),
    );
  }

  Widget com3(String img, String tex1, String tex2, String tex3,
      String remark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset(img, height: 45),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tex1,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Image.asset(ConstanceData.h16, height: 13),
                        const SizedBox(width: 4),
                        Text(tex2,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                )
              ],
            ),
            Text(tex3,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 12,
                    color: Theme.of(context).disabledColor)),
          ],
        ),
        const SizedBox(height: 15),
        Text(remark,
            style: Theme.of(context)
                .textTheme
                .displayLarge!
                .copyWith(fontSize: 13, height: 1.4)),
      ],
    );
  }
}