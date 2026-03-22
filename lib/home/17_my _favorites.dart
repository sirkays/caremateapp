// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, file_names

import 'package:cached_network_image/cached_network_image.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/38_caregiver_profile_scoll.dart';
import 'package:caremate/auth/auth_service.dart';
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

// ─── Screen ───────────────────────────────────────────────────────────────────
class MyFavoritesScreen extends StatelessWidget {
  const MyFavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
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
                  Text('My Favourites',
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
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('favourites')
                    .where('favourite.uid', isEqualTo: uid)
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState ==
                      ConnectionState.waiting &&
                      !snap.hasData) {
                    return _FavouritesSkeleton(
                        isDark: isDark, screenW: screenW);
                  }

                  if (!snap.hasData ||
                      snap.data!.docs.isEmpty) {
                    return _EmptyState(primary: primary);
                  }

                  final docs = snap.data!.docs;
                  final userUid =
                      AuthService().getCurrentUser()!.uid;

                  // Responsive: 1 col phone, 2 col tablet, 3 col large
                  if (screenW < 600) {
                    return ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                          16, 4, 16, safePad.bottom + 24),
                      itemCount: docs.length,
                      itemBuilder: (_, i) => _FavCard(
                        favDoc: docs[i],
                        userUid: userUid,
                        isDark: isDark,
                        primary: primary,
                      ),
                    );
                  }

                  // Tablet grid
                  final cols = screenW < 900 ? 2 : 3;
                  const gap = 14.0;
                  const hPad = 16.0;
                  final itemW = (screenW -
                      hPad * 2 -
                      gap * (cols - 1)) /
                      cols;

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                        hPad, 4, hPad, safePad.bottom + 24),
                    child: Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: docs
                          .map((d) => SizedBox(
                        width: itemW,
                        child: _FavCard(
                          favDoc: d,
                          userUid: userUid,
                          isDark: isDark,
                          primary: primary,
                        ),
                      ))
                          .toList(),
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
}

// ─── Favourite card ───────────────────────────────────────────────────────────
class _FavCard extends StatelessWidget {
  final QueryDocumentSnapshot favDoc;
  final String userUid;
  final bool isDark;
  final Color primary;

  const _FavCard({
    required this.favDoc,
    required this.userUid,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final caregiverUid =
    favDoc['favourite']['caregiver_uid'] as String;

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(caregiverUid)
          .get(),
      builder: (context, snap) {
        // Skeleton while loading
        if (snap.connectionState == ConnectionState.waiting &&
            !snap.hasData) {
          return _CardSkeleton(isDark: isDark);
        }

        if (!snap.hasData || !snap.data!.exists) {
          return const SizedBox.shrink();
        }

        final cg = snap.data!.data() as Map<String, dynamic>;
        final info = cg['userInfo'] as Map<String, dynamic>? ?? {};
        final avail =
            cg['availabilityData'] as Map<String, dynamic>? ?? {};
        final hours =
            avail['workingHours'] as Map<String, dynamic>? ?? {};
        final care =
            cg['userCare'] as Map<String, dynamic>? ?? {};
        final verified = cg['verified'] == true;

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CaregiverProfileScollScreen(
                    receiverUid: caregiverUid),
              ),
            ),
            borderRadius: BorderRadius.circular(20),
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
                  // ── Top row ───────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        // Avatar with online + verified
                        _AvatarCell(
                            uid: caregiverUid,
                            verified: verified,
                            primary: primary),
                        const SizedBox(width: 14),

                        // Info column
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      info['fullName'] ?? '—',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                          fontSize: 14,
                                          fontWeight:
                                          FontWeight.bold),
                                      maxLines: 1,
                                      overflow:
                                      TextOverflow.ellipsis,
                                    ),
                                  ),
                                  // Heart button
                                  _HeartButton(
                                    userUid: userUid,
                                    caregiverUid: caregiverUid,
                                    primary: primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              _MetaRow(
                                icon: ConstanceData.e01,
                                label: 'Pref',
                                value: avail[
                                'locationPreferences'] ??
                                    '—',
                              ),
                              const SizedBox(height: 5),
                              _MetaRow(
                                icon: ConstanceData.h15,
                                value: info['address'] ?? '—',
                              ),
                              const SizedBox(height: 5),
                              _MetaRow(
                                icon: ConstanceData.b5,
                                value:
                                '${hours['start_time'] ?? '—'} – ${hours['end_time'] ?? '—'}',
                                bold: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: isDark
                        ? Colors.white10
                        : Colors.grey.shade100,
                  ),

                  // ── Rating row ─────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        _RatingStream(
                            caregiverUid: caregiverUid),
                        const Spacer(),
                        // Care count chip
                        if ((care['count'] ?? '').isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: primary.withOpacity(0.1),
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Care for ${care['count']}',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: primary,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─── Avatar with online dot + verified badge ──────────────────────────────────
class _AvatarCell extends StatelessWidget {
  final String uid;
  final bool verified;
  final Color primary;
  const _AvatarCell(
      {required this.uid,
        required this.verified,
        required this.primary});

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
          builder: (_, userSnap) {
            String? url;
            if (userSnap.hasData && userSnap.data!.exists) {
              url = (userSnap.data!.data()
              as Map<String, dynamic>)['profileImageUrl']
              as String?;
            }
            return Stack(
              clipBehavior: Clip.none,
              children: [
                ClipOval(
                  child: SizedBox(
                    width: 58,
                    height: 58,
                    child: url?.isNotEmpty == true
                        ? CachedNetworkImage(
                      imageUrl: url!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => _Shimmer(
                          width: 58,
                          height: 58,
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
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color:
                            Theme.of(context).cardColor,
                            width: 2),
                      ),
                    ),
                  ),
                if (verified)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Image.asset(ConstanceData.e02,
                        height: 16),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

// ─── Heart (favourite) button ─────────────────────────────────────────────────
class _HeartButton extends StatefulWidget {
  final String userUid;
  final String caregiverUid;
  final Color primary;
  const _HeartButton(
      {required this.userUid,
        required this.caregiverUid,
        required this.primary});

  @override
  State<_HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<_HeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 150));
    _scale = Tween<double>(begin: 1.0, end: 0.75)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _toggle(bool isFav, String? docId) async {
    _ctrl.forward().then((_) => _ctrl.reverse());
    if (isFav && docId != null) {
      await FirebaseFirestore.instance
          .collection('favourites')
          .doc(docId)
          .delete();
    } else {
      await FirebaseFirestore.instance
          .collection('favourites')
          .add({
        'favourite': {
          'uid': widget.userUid,
          'caregiver_uid': widget.caregiverUid,
        },
        'created_at': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance
          .collection('favourites')
          .where('favourite', isEqualTo: {
        'uid': widget.userUid,
        'caregiver_uid': widget.caregiverUid,
      }).get(),
      builder: (_, snap) {
        if (!snap.hasData) {
          return const SizedBox(width: 28, height: 28);
        }
        final isFav = snap.data!.docs.isNotEmpty;
        final docId = isFav ? snap.data!.docs.first.id : null;

        return StatefulBuilder(builder: (_, setS) {
          bool localFav = isFav;
          String? localDocId = docId;

          return ScaleTransition(
            scale: _scale,
            child: GestureDetector(
              onTap: () async {
                await _toggle(localFav, localDocId);
                setS(() => localFav = !localFav);
              },
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: localFav
                      ? const Color(0xFFFFEBEE)
                      : (AppTheme.isLightTheme
                      ? Colors.grey.shade100
                      : Colors.white10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  localFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: localFav
                      ? Colors.red.shade400
                      : Theme.of(context).disabledColor,
                  size: 18,
                ),
              ),
            ),
          );
        });
      },
    );
  }
}

// ─── Meta info row ────────────────────────────────────────────────────────────
class _MetaRow extends StatelessWidget {
  final String icon;
  final String? label;
  final String value;
  final bool bold;
  const _MetaRow(
      {required this.icon,
        required this.value,
        this.label,
        this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(icon, height: 14),
        const SizedBox(width: 5),
        if (label != null) ...[
          Text(label!,
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(
                  fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
              fontSize: 10,
              fontWeight:
              bold ? FontWeight.bold : FontWeight.normal,
              color: bold
                  ? null
                  : Theme.of(context).disabledColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ─── Rating stream ────────────────────────────────────────────────────────────
class _RatingStream extends StatelessWidget {
  final String caregiverUid;
  const _RatingStream({required this.caregiverUid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_feedback')
          .where('caregiver_uid', isEqualTo: caregiverUid)
          .snapshots(),
      builder: (_, snap) {
        int total = snap.data?.docs.length ?? 0;
        double avg = 0;
        if (total > 0) {
          double sum = 0;
          for (final d in snap.data!.docs) {
            final data = d.data() as Map<String, dynamic>;
            sum += (data['rating'] as num?)?.toDouble() ?? 0;
          }
          avg = sum / total;
        }
        return Row(children: [
          Image.asset(ConstanceData.h16, height: 14),
          const SizedBox(width: 4),
          Text(avg.toStringAsFixed(1),
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(
                  fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(width: 3),
          Text('($total)',
              style: Theme.of(context)
                  .textTheme
                  .displayLarge!
                  .copyWith(
                  fontSize: 11,
                  color: Theme.of(context).disabledColor)),
        ]);
      },
    );
  }
}

// ─── Card skeleton ────────────────────────────────────────────────────────────
class _CardSkeleton extends StatelessWidget {
  final bool isDark;
  const _CardSkeleton({required this.isDark});

  @override
  Widget build(BuildContext context) {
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
                  : Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Shimmer(width: 58, height: 58, circle: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Shimmer(
                          width: double.infinity,
                          height: 14,
                          radius: 6),
                      const SizedBox(height: 8),
                      _Shimmer(width: 160, height: 10, radius: 5),
                      const SizedBox(height: 6),
                      _Shimmer(width: 120, height: 10, radius: 5),
                      const SizedBox(height: 6),
                      _Shimmer(width: 140, height: 10, radius: 5),
                    ],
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
            Row(children: [
              _Shimmer(width: 80, height: 12, radius: 6),
              const Spacer(),
              _Shimmer(width: 70, height: 24, radius: 12),
            ]),
          ],
        ),
      ),
    );
  }
}

// ─── Skeleton list ────────────────────────────────────────────────────────────
class _FavouritesSkeleton extends StatelessWidget {
  final bool isDark;
  final double screenW;
  const _FavouritesSkeleton(
      {required this.isDark, required this.screenW});

  @override
  Widget build(BuildContext context) {
    if (screenW < 600) {
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: 3,
        itemBuilder: (_, __) => _CardSkeleton(isDark: isDark),
      );
    }
    final cols = screenW < 900 ? 2 : 3;
    const gap = 14.0;
    const hPad = 16.0;
    final itemW =
        (screenW - hPad * 2 - gap * (cols - 1)) / cols;
    return SingleChildScrollView(
      padding:
      const EdgeInsets.fromLTRB(hPad, 4, hPad, 24),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: List.generate(
            cols * 2,
                (_) => SizedBox(
                width: itemW,
                child: _CardSkeleton(isDark: isDark))),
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
              child: Icon(Icons.favorite_border_rounded,
                  size: 40, color: primary),
            ),
            const SizedBox(height: 20),
            Text('No Favourites Yet',
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              'Caregivers you save will appear here. Browse and tap the heart icon to add them.',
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