// ignore_for_file: deprecated_member_use, library_private_types_in_public_api,
// avoid_unnecessary_containers, constant_identifier_names,
// prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/Find.dart';
import 'package:caremate/More/85_more_my_post.dart';
import 'package:caremate/More/more.dart';
import 'package:caremate/Splash/onboarding.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/home/caregiver_home.dart';
import 'package:caremate/messages/Messages.dart';
import 'package:flutter/material.dart';
import 'package:caremate/Constance/constance.dart';

enum GiverTabType { messages, home, request, more }

// ─── Tab model ────────────────────────────────────────────────────────────────
class _GiverTab {
  final GiverTabType type;
  final String label;
  final String icon;
  _GiverTab(this.type, this.label, this.icon);
}

// ─── Page screen ──────────────────────────────────────────────────────────────
class PageScreenGiver extends StatefulWidget {
  const PageScreenGiver({super.key});

  @override
  _PageScreenGiverState createState() => _PageScreenGiverState();
}

class _PageScreenGiverState extends State<PageScreenGiver>
    with TickerProviderStateMixin {
  late final AnimationController _pageAnim;
  late Widget _indexView;
  GiverTabType _activeTab = GiverTabType.home;
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _pageAnim = AnimationController(
        duration: const Duration(milliseconds: 300), vsync: this);
    _indexView = CareGiverHome(animationController: _pageAnim);
    _pageAnim.forward();
  }

  @override
  void dispose() {
    _pageAnim.dispose();
    super.dispose();
  }

  void _tabClick(GiverTabType type) {
    if (type == _activeTab) return;
    _pageAnim.reverse().then((_) {
      setState(() {
        _activeTab = type;
        switch (type) {
          case GiverTabType.home:
            _indexView =
                CareGiverHome(animationController: _pageAnim);
            break;
          case GiverTabType.messages:
            _indexView =
                MessagesScreen(animationController: _pageAnim);
            break;
          case GiverTabType.request:
            _indexView = MoreMyPostScreen(page: '0');
            break;
          case GiverTabType.more:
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
    return Scaffold(
      backgroundColor: AppTheme.getTheme().colorScheme.background,
      extendBody: true,
      body: _indexView,
      bottomNavigationBar: _GiverNavBar(
        activeTab: _activeTab,
        bottomPad: MediaQuery.of(context).padding.bottom,
        onTap: _tabClick,
      ),
    );
  }
}

// ─── Nav bar ──────────────────────────────────────────────────────────────────
class _GiverNavBar extends StatelessWidget {
  final GiverTabType activeTab;
  final double bottomPad;
  final ValueChanged<GiverTabType> onTap;

  const _GiverNavBar({
    required this.activeTab,
    required this.bottomPad,
    required this.onTap,
  });

  // Left side: 1 tab | Centre: Home FAB | Right side: 2 tabs
  static final _leftTabs = [
    _GiverTab(GiverTabType.messages, 'Messages', ConstanceData.h3),
  ];
  static final _rightTabs = [
    _GiverTab(GiverTabType.request, 'Request', ConstanceData.h4),
    _GiverTab(GiverTabType.more, 'More', ConstanceData.h5),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = !AppTheme.isLightTheme;
    final primary = Theme.of(context).primaryColor;
    final bg = isDark ? const Color(0xFF111827) : Colors.white;

    return Padding(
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
            // ── Tab rows ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left — 1 tab, given more horizontal breathing room
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _leftTabs
                          .map((t) => t._buildTab(
                          context, activeTab, primary, onTap))
                          .toList(),
                    ),
                  ),

                  // Centre gap for the FAB
                  const SizedBox(width: 72),

                  // Right — 2 tabs
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _rightTabs
                          .map((t) => t._buildTab(
                          context, activeTab, primary, onTap))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),

            // ── Centre Home FAB ────────────────────────────────────────
            Positioned(
              top: -22,
              child: _GiverHomeFab(
                isActive: activeTab == GiverTabType.home,
                primary: primary,
                isDark: isDark,
                onTap: () => onTap(GiverTabType.home),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Home FAB ─────────────────────────────────────────────────────────────────
class _GiverHomeFab extends StatefulWidget {
  final bool isActive;
  final Color primary;
  final bool isDark;
  final VoidCallback onTap;

  const _GiverHomeFab({
    required this.isActive,
    required this.primary,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_GiverHomeFab> createState() => _GiverHomeFabState();
}

class _GiverHomeFabState extends State<_GiverHomeFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 180));
    _scale = Tween<double>(begin: 1.0, end: 0.88).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Outer glow ring (only when active) ──────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: widget.isActive ? 68 : 62,
              height: widget.isActive ? 68 : 62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.isActive
                    ? widget.primary.withOpacity(0.15)
                    : Colors.transparent,
              ),
              child: Center(
                // ── Inner button ─────────────────────────────────────
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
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
                        spreadRadius: 1,
                        offset: const Offset(0, 5),
                      ),
                    ]
                        : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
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
              ),
            ),
            const SizedBox(height: 2),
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

// ─── Side tab ─────────────────────────────────────────────────────────────────
extension _GiverTabExt on _GiverTab {
  Widget _buildTab(
      BuildContext context,
      GiverTabType active,
      Color primary,
      ValueChanged<GiverTabType> onTap,
      ) {
    final isActive = active == type;
    final isDark = !AppTheme.isLightTheme;

    return InkWell(
      onTap: () => onTap(type),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Active indicator dot
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: isActive ? 18 : 0,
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