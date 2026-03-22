// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/More/make_payment.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/chat/chat_service.dart';
import 'com_wdiget.dart';

// ─── Shimmer box (self-contained, no external package needed) ─────────────────
class _ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double radius;
  const _ShimmerBox(
      {required this.width, required this.height, this.radius = 8});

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
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    _anim =
        Tween<double>(begin: 0.25, end: 0.85).animate(_ctrl);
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
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

// ─── Skeleton chat item ───────────────────────────────────────────────────────
class _SkeletonChatItem extends StatelessWidget {
  const _SkeletonChatItem();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Row(
        children: [
          const _ShimmerBox(width: 52, height: 52, radius: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _ShimmerBox(
                        width: MediaQuery.of(context).size.width * 0.35,
                        height: 13,
                        radius: 6),
                    const _ShimmerBox(width: 40, height: 11, radius: 6),
                  ],
                ),
                const SizedBox(height: 8),
                _ShimmerBox(
                    width: MediaQuery.of(context).size.width * 0.55,
                    height: 11,
                    radius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Main Screen ──────────────────────────────────────────────────────────────
class MessagesScreen extends StatefulWidget {
  final AnimationController animationController;
  const MessagesScreen(
      {Key? key, required this.animationController})
      : super(key: key);

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen>
    with TickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;

  final ChatService _chatService = ChatService();
  final AuthService _authService = AuthService();

  String _searchQuery = '';
  List<Map<String, dynamic>>? _chatData;
  bool _isLoading = true;
  bool _hasError = false;
  bool _isSubscribed = true; // true until proven otherwise

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _searchController = TextEditingController()
      ..addListener(() {
        setState(() => _searchQuery = _searchController.text.toLowerCase());
      });

    widget.animationController.forward();
    _loadChatData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadChatData({bool forceRefresh = false}) async {
    if (_chatData != null && !forceRefresh) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final user = _authService.getCurrentUser();
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        setState(() => _isLoading = false);
        return;
      }

      final userData = userDoc.data() as Map<String, dynamic>;
      final userType = userData['userType'] as String?;

      if (userType != 'giver') {
        final exp =
        userData['userSubscriptionExpireDate'] as Timestamp?;
        if (exp == null || exp.toDate().isBefore(DateTime.now())) {
          setState(() {
            _isSubscribed = false;
            _isLoading = false;
          });
          return;
        }
      }

      final chatData =
      await _chatService.getUsersStream(user.uid).first;

      if (mounted) {
        setState(() {
          _chatData = chatData;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    }
  }

  List<Map<String, dynamic>> get _filtered {
    if (_chatData == null) return [];
    final currentEmail = _authService.getCurrentUser()?.email ?? '';
    return _chatData!.where((u) {
      if (u['email'] == currentEmail) return false;
      if (_searchQuery.isEmpty) return true;
      final name = (u['fullName'] ?? '').toString().toLowerCase();
      final email = (u['email'] ?? '').toString().toLowerCase();
      return name.contains(_searchQuery) ||
          email.contains(_searchQuery);
    }).toList();
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;

    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (_, __) => FadeTransition(
        opacity: widget.animationController,
        child: Transform.translate(
          offset: Offset(
              0, 30 * (1.0 - widget.animationController.value)),
          child: Scaffold(
            backgroundColor:
            Theme.of(context).scaffoldBackgroundColor,
            body: SafeArea(
              child: Column(
                children: [
                  _buildHeader(context, isDark),
                  _buildSearchBar(context, isDark),
                  Expanded(child: _buildBody(context, isDark)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Messages',
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              if (_chatData != null && _filtered.isNotEmpty)
                Text('${_filtered.length} conversation${_filtered.length == 1 ? '' : 's'}',
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(
                        fontSize: 12,
                        color: Theme.of(context).disabledColor)),
            ],
          ),
          // Refresh button
          InkWell(
            onTap: () => _loadChatData(forceRefresh: true),
            borderRadius: BorderRadius.circular(12),
            child: AnimatedRotation(
              turns: _isLoading ? 1 : 0,
              duration: const Duration(milliseconds: 600),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white10
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.refresh_rounded,
                    size: 20,
                    color: Theme.of(context).primaryColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Search bar ─────────────────────────────────────────────────────────────
  Widget _buildSearchBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDark ? Colors.white10 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(Icons.search_rounded,
                size: 20,
                color: Theme.of(context).disabledColor),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 14),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search by name or email…',
                  hintStyle: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).disabledColor),
                ),
              ),
            ),
            if (_searchQuery.isNotEmpty)
              InkWell(
                onTap: () {
                  _searchController.clear();
                  FocusManager.instance.primaryFocus?.unfocus();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.close_rounded,
                      size: 18,
                      color: Theme.of(context).disabledColor),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Body dispatch ──────────────────────────────────────────────────────────
  Widget _buildBody(BuildContext context, bool isDark) {
    if (_isLoading) return _buildSkeleton();
    if (_hasError) return _buildError();
    if (!_isSubscribed) return _buildSubscribeWall(context);

    final list = _filtered;
    if (list.isEmpty) {
      return _buildEmptyState(
          context,
          _searchQuery.isNotEmpty
              ? 'No results for "$_searchQuery"'
              : 'No conversations yet',
          _searchQuery.isNotEmpty
              ? Icons.search_off_rounded
              : Icons.chat_bubble_outline_rounded,
          showSubscribe: false);
    }

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.translucent,
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        itemCount: list.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          indent: 70,
          color: isDark ? Colors.white10 : Colors.grey.shade100,
        ),
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: ComWidget(
            img1: ConstanceData.avatar2,
            username: list[i]['fullName'],
            email: list[i]['email'],
            uid: list[i]['uid'],
          ),
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      itemCount: 6,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        indent: 70,
        color: AppTheme.isLightTheme
            ? Colors.grey.shade100
            : Colors.white10,
      ),
      itemBuilder: (_, __) => const _SkeletonChatItem(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded,
              size: 52, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text('Failed to load messages',
              style: TextStyle(
                  color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _loadChatData(forceRefresh: true),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Try again'),
            style: FilledButton.styleFrom(
              backgroundColor:
              Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String msg,
      IconData icon,
      {bool showSubscribe = false}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .primaryColor
                    .withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon,
                  size: 40,
                  color: Theme.of(context).primaryColor),
            ),
            const SizedBox(height: 20),
            Text(msg,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Try a different name or email.'
                  : 'Start a request with a caregiver to begin chatting.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(
                  fontSize: 13,
                  color: Theme.of(context).disabledColor,
                  height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscribeWall(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primary.withOpacity(0.15),
                    primary.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.lock_outline_rounded,
                  size: 44, color: primary),
            ),
            const SizedBox(height: 24),
            Text('Subscription Required',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(
              'Upgrade your plan to unlock messaging and connect directly with caregivers.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(
                  fontSize: 13,
                  color: Theme.of(context).disabledColor,
                  height: 1.6),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MakePaymentScreen()),
                ),
                icon: const Icon(Icons.star_rounded, size: 18),
                label: const Text('Subscribe Now',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => _loadChatData(forceRefresh: true),
              child: Text('Already subscribed? Refresh',
                  style: TextStyle(
                      color: primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}