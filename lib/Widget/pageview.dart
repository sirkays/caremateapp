// ignore_for_file: deprecated_member_use, library_private_types_in_public_api,
// avoid_unnecessary_containers, sized_box_for_whitespace, constant_identifier_names,
// prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/Find.dart';
import 'package:caremate/More/85_more_my_post.dart';
import 'package:caremate/More/more.dart';
import 'package:caremate/Splash/onboarding.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/home/caregiver_home.dart';
import 'package:caremate/home/home_screen1.dart';
import 'package:caremate/messages/Messages.dart';
import 'package:flutter/material.dart';
import 'package:caremate/Constance/constance.dart';

// ─── Tab model ────────────────────────────────────────────────────────────────
enum BottomBarType { find, messages, home, request, more }

class _TabItem {
  final BottomBarType type;
  final String label;
  final String icon;
  _TabItem(this.type, this.label, this.icon);
}

// ─── Page screen ──────────────────────────────────────────────────────────────
class PageScreen extends StatefulWidget {
  const PageScreen({super.key});

  @override
  _PageScreenState createState() => _PageScreenState();
}

class _PageScreenState extends State<PageScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pageAnim;
  late Widget _indexView;
  BottomBarType _activeTab = BottomBarType.home;
  String userType = 'hire';
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _pageAnim = AnimationController(
        duration: const Duration(milliseconds: 300), vsync: this);
    _indexView = HomeScreen(animationController: _pageAnim);
    _pageAnim.forward();
  }

  @override
  void dispose() {
    _pageAnim.dispose();
    super.dispose();
  }

  void _tabClick(BottomBarType type) {
    if (type == _activeTab) return;
    _pageAnim.reverse().then((_) {
      setState(() {
        _activeTab = type;
        switch (type) {
          case BottomBarType.home:
            _indexView = userType == 'giver'
                ? CareGiverHome(animationController: _pageAnim)
                : HomeScreen(animationController: _pageAnim);
            break;
          case BottomBarType.find:
            _indexView =
                FindScreen(animationController: _pageAnim);
            break;
          case BottomBarType.messages:
            _indexView =
                MessagesScreen(animationController: _pageAnim);
            break;
          case BottomBarType.request:
            _indexView = MoreMyPostScreen(page: '0');
            break;
          case BottomBarType.more:
            _indexView =
                MoreScreen(animationController: _pageAnim);
            break;
        }
      });
      _pageAnim.forward();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor:
      AppTheme.getTheme().colorScheme.background,
      // extendBody lets the content scroll behind the floating nav bar
      extendBody: true,
      body: _indexView,
      bottomNavigationBar: _FloatingNavBar(
        activeTab: _activeTab,
        bottomPad: bottomPad,
        onTap: _tabClick,
      ),
    );
  }
}

// ─── Floating nav bar widget ──────────────────────────────────────────────────
class _FloatingNavBar extends StatelessWidget {
  final BottomBarType activeTab;
  final double bottomPad;
  final ValueChanged<BottomBarType> onTap;

  const _FloatingNavBar({
    required this.activeTab,
    required this.bottomPad,
    required this.onTap,
  });

  static final _tabs = [
    _TabItem(BottomBarType.find, 'Find', ConstanceData.h2),
    _TabItem(BottomBarType.messages, 'Messages', ConstanceData.h3),
    // home is rendered separately as the centre FAB
    _TabItem(BottomBarType.request, 'Request', ConstanceData.h4),
    _TabItem(BottomBarType.more, 'More', ConstanceData.h5),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    final bg =
    isDark ? const Color(0xFF111827) : Colors.white;

    return Padding(
      // Floating margin: lifts the bar off the bottom edge
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPad + 12),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.5)
                  : Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // ── Four side tabs ───────────────────────────────────────────
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
                children: [
                  // Left 2
                  _tabs[0]._buildTab(
                      context, activeTab, primary, onTap),
                  _tabs[1]._buildTab(
                      context, activeTab, primary, onTap),
                  // Centre gap (the FAB sits here)
                  const SizedBox(width: 64),
                  // Right 2
                  _tabs[2]._buildTab(
                      context, activeTab, primary, onTap),
                  _tabs[3]._buildTab(
                      context, activeTab, primary, onTap),
                ],
              ),
            ),

            // ── Centre Home FAB ──────────────────────────────────────────
            Positioned(
              top: -20, // Lifts above the bar
              child: _HomeFab(
                isActive: activeTab == BottomBarType.home,
                primary: primary,
                isDark: isDark,
                onTap: () => onTap(BottomBarType.home),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Centre Home FAB ──────────────────────────────────────────────────────────
class _HomeFab extends StatefulWidget {
  final bool isActive;
  final Color primary;
  final bool isDark;
  final VoidCallback onTap;

  const _HomeFab({
    required this.isActive,
    required this.primary,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_HomeFab> createState() => _HomeFabState();
}

class _HomeFabState extends State<_HomeFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 200));
    _scale = Tween<double>(begin: 1.0, end: 0.88)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTapDown(_) => _ctrl.forward();
  void _onTapUp(_) {
    _ctrl.reverse();
    widget.onTap();
  }
  void _onTapCancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scale,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // Active: solid primary; inactive: subtle surface
                color: widget.isActive
                    ? const Color(0xFFE3F4FE)   // faint sky-blue tint
                    : (widget.isDark
                    ? const Color(0xFF1F2937)
                    : Colors.white),
                border: Border.all(
                  color: widget.isActive
                      ? widget.primary.withOpacity(0.25)
                      : (widget.isDark
                      ? Colors.white12
                      : Colors.grey.shade200),
                  width: widget.isActive ? 2 : 1.5,
                ),
                boxShadow: widget.isActive
                    ? [
                  BoxShadow(
                    color: widget.primary.withOpacity(0.18),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ]
                    : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset(
                  ConstanceData.icon3,
                  height: widget.isActive ? 30 : 26,
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: widget.isActive
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: widget.isActive
                    ? widget.primary
                    : (widget.isDark
                    ? Colors.white38
                    : Colors.grey.shade400),
              ),
              child: const Text('Home'),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Side tab item ────────────────────────────────────────────────────────────
extension _TabItemExt on _TabItem {
  Widget _buildTab(
      BuildContext context,
      BottomBarType active,
      Color primary,
      ValueChanged<BottomBarType> onTap,
      ) {
    final isActive = active == type;
    final isDark = !AppTheme.isLightTheme;

    return InkWell(
      onTap: () => onTap(type),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Active: coloured dot indicator above icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: isActive ? 16 : 0,
              margin: const EdgeInsets.only(bottom: 3),
              decoration: BoxDecoration(
                color: primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Image.asset(
              icon,
              height: 20,
              color: isActive
                  ? primary
                  : (isDark
                  ? Colors.white38
                  : Colors.grey.shade400),
            ),
            const SizedBox(height: 3),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: isActive
                    ? primary
                    : (isDark
                    ? Colors.white38
                    : Colors.grey.shade400),
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}