// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/More/85_more_my_post.dart';
import 'package:caremate/More/87_more_my_profile.dart';
import 'package:caremate/More/make_payment.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/home/17_my%20_favorites.dart';
import 'package:caremate/Splash/onboarding.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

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
            borderRadius:
            widget.circle ? null : BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────
class MoreScreen extends StatefulWidget {
  final AnimationController animationController;
  const MoreScreen({super.key, required this.animationController});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> with TickerProviderStateMixin {
  String? _profileImageUrl;
  String _username = '';
  String _email = '';
  String? _userType;
  bool _loading = true;

  static String? _cachedImageUrl;

  @override
  void initState() {
    super.initState();
    widget.animationController.forward();
    _init();
  }

  Future<void> _init() async {
    await Future.wait([_loadUser(), _loadProfileImage()]);
  }

  Future<void> _loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .get();
    if (mounted && doc.exists) {
      final d = doc.data() as Map<String, dynamic>;
      setState(() {
        _username = d['fullName'] ?? '';
        _email = d['email'] ?? '';
        _userType = d['userType'] as String?;
        _loading = false;
      });
    }
  }

  Future<void> _loadProfileImage() async {
    if (_cachedImageUrl != null) {
      if (mounted) setState(() => _profileImageUrl = _cachedImageUrl);
      return;
    }
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .get();
    if (mounted) {
      final url = (doc.data() ?? {})['profileImageUrl'] as String?;
      _cachedImageUrl = url;
      setState(() => _profileImageUrl = url);
    }
  }

  Future<void> _launchURL(String link) async {
    final uri = Uri.parse(link);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open link')));
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Log out?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('You will be signed out of your account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:
            Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Log out'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final auth = AuthService();
    await auth.signOut();
    final box = await Hive.openBox('userBox');
    await box.delete('userType');

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OnBoardingScreen()),
      );
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: CustomScrollView(
                    slivers: [
                      // ── Profile card ─────────────────────────────
                      SliverToBoxAdapter(
                        child: _ProfileCard(
                          username: _username,
                          email: _email,
                          profileImageUrl: _profileImageUrl,
                          loading: _loading,
                          isDark: isDark,
                          primary: primary,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => MoreMyProfileScreen()),
                          ),
                        ),
                      ),

                      // ── My Details section ────────────────────────
                      SliverToBoxAdapter(
                        child: _SectionLabel(label: 'My Details'),
                      ),
                      SliverToBoxAdapter(
                        child: _MenuGroup(
                          isDark: isDark,
                          items: [
                            _MenuItem(
                              icon: Icons.assignment_outlined,
                              iconBg: const Color(0xFF53C4FE),
                              label: 'Active Requests',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        MoreMyPostScreen()),
                              ),
                            ),
                            if (!_loading && _userType == 'hire') ...[
                              _MenuItem(
                                icon: Icons.star_rounded,
                                iconBg: const Color(0xFFFA9F42),
                                label: 'Subscriptions',
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          MakePaymentScreen()),
                                ),
                              ),
                              _MenuItem(
                                icon: Icons.favorite_rounded,
                                iconBg: const Color(0xFFFA4169),
                                label: 'Favourites',
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          MyFavoritesScreen()),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // ── Application section ───────────────────────
                      SliverToBoxAdapter(
                        child: _SectionLabel(label: 'Application'),
                      ),
                      SliverToBoxAdapter(
                        child: _MenuGroup(
                          isDark: isDark,
                          items: [
                            _MenuItem(
                              icon: Icons.info_outline_rounded,
                              iconBg: const Color(0xFF6C63FF),
                              label: 'About Caremate',
                              onTap: () => _launchURL(
                                  'https://caremateapp.com/#about'),
                            ),
                            _MenuItem(
                              icon: Icons.help_outline_rounded,
                              iconBg: const Color(0xFF00B4A2),
                              label: 'Help & FAQ',
                              onTap: () => _launchURL(
                                  'https://caremateapp.com/#contact'),
                            ),
                            _MenuItem(
                              icon: Icons.shield_outlined,
                              iconBg: const Color(0xFF4CAF50),
                              label: 'Privacy & Policy',
                              onTap: () => _launchURL(
                                  'https://caremateapp.com/#privacy_policy'),
                            ),
                          ],
                        ),
                      ),

                      // ── Theme toggle ──────────────────────────────
                      SliverToBoxAdapter(
                        child: _SectionLabel(label: 'Appearance'),
                      ),
                      SliverToBoxAdapter(
                        child: _ThemeToggleTile(isDark: isDark),
                      ),

                      // ── Logout ────────────────────────────────────
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                              16, 8, 16, 12),
                          child: _LogoutButton(onTap: _logout),
                        ),
                      ),

                      SliverToBoxAdapter(
                        child: SizedBox(height: safePad.bottom + 100),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Profile card ─────────────────────────────────────────────────────────────
class _ProfileCard extends StatelessWidget {
  final String username;
  final String email;
  final String? profileImageUrl;
  final bool loading;
  final bool isDark;
  final Color primary;
  final VoidCallback onTap;

  const _ProfileCard({
    required this.username,
    required this.email,
    required this.profileImageUrl,
    required this.loading,
    required this.isDark,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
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
          child: Row(
            children: [
              // Avatar
              Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: profileImageUrl?.isNotEmpty == true
                          ? CachedNetworkImage(
                        imageUrl: profileImageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => _Shimmer(
                            width: 64,
                            height: 64,
                            circle: true),
                        errorWidget: (_, __, ___) => Image.asset(
                            ConstanceData.b26,
                            fit: BoxFit.cover),
                      )
                          : Image.asset(ConstanceData.b26,
                          fit: BoxFit.cover),
                    ),
                  ),
                  // Edit badge
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Theme.of(context).cardColor,
                            width: 1.5),
                      ),
                      child: const Icon(Icons.edit_rounded,
                          size: 11, color: Colors.white),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    loading
                        ? _Shimmer(width: 130, height: 15, radius: 6)
                        : Text(username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    loading
                        ? _Shimmer(width: 180, height: 12, radius: 5)
                        : Text(email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                            fontSize: 12,
                            color: Theme.of(context)
                                .disabledColor)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text('View Profile',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: primary)),
                    ),
                  ],
                ),
              ),

              Icon(Icons.chevron_right_rounded,
                  color: Theme.of(context).disabledColor, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
      child: Text(label,
          style: Theme.of(context).textTheme.displayLarge!.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).disabledColor,
              letterSpacing: 0.5)),
    );
  }
}

// ─── Menu group ───────────────────────────────────────────────────────────────
class _MenuItem {
  final IconData icon;
  final Color iconBg;
  final String label;
  final VoidCallback onTap;
  const _MenuItem(
      {required this.icon,
        required this.iconBg,
        required this.label,
        required this.onTap});
}

class _MenuGroup extends StatelessWidget {
  final List<_MenuItem> items;
  final bool isDark;
  const _MenuGroup({required this.items, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
        child: Column(
          children: items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            final isLast = i == items.length - 1;
            return _MenuRow(
              item: item,
              isDark: isDark,
              showDivider: !isLast,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final _MenuItem item;
  final bool isDark;
  final bool showDivider;
  const _MenuRow(
      {required this.item,
        required this.isDark,
        required this.showDivider});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          children: [
            Row(
              children: [
                // Coloured icon badge
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: item.iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.icon,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(item.label,
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 14)),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: Theme.of(context).disabledColor,
                    size: 20),
              ],
            ),
            if (showDivider) ...[
              const SizedBox(height: 14),
              Divider(
                height: 1,
                indent: 54,
                color: isDark
                    ? Colors.white10
                    : Colors.grey.shade100,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Theme toggle tile ────────────────────────────────────────────────────────
class _ThemeToggleTile extends StatelessWidget {
  final bool isDark;
  const _ThemeToggleTile({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF3A3A5C)
                      : const Color(0xFFFFC107),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                    isDark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: Colors.white,
                    size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text('Dark Mode',
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14)),
              ),
              CupertinoSwitch(
                value: isDark,
                activeColor: Theme.of(context).primaryColor,
                onChanged: (val) {
                  AppTheme.isLightTheme = !val;
                  // Trigger rebuild — hook into your theme notifier if available
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Logout button ────────────────────────────────────────────────────────────
class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.red.shade50.withOpacity(
              AppTheme.isLightTheme ? 1.0 : 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: Colors.red.shade200.withOpacity(
                  AppTheme.isLightTheme ? 1.0 : 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded,
                color: Colors.red.shade600, size: 20),
            const SizedBox(width: 10),
            Text('Log out',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade600)),
          ],
        ),
      ),
    );
  }
}