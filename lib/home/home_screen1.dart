// ignore_for_file: prefer_const_constructors, annotate_overrides, unnecessary_new, prefer_const_literals_to_create_immutables

import 'package:cached_network_image/cached_network_image.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/37_caregiver_profile.dart';
import 'package:caremate/Find/38_caregiver_profile_scoll.dart';
import 'package:caremate/Find/Find.dart';
import 'package:caremate/More/87_more_my_profile.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/caregiver_info/personal_info.dart';
import 'package:caremate/home/15_home_next_Interview_notification.dart';
import 'package:caremate/home/17_my%20_favorites.dart';
import 'package:caremate/home/24_notification_application.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart' hide Query;
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  final AnimationController animationController;

  const HomeScreen({super.key, required this.animationController});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late ScrollController controller;

  final AuthService _authService = AuthService();
  bool _isCaregiver = false;
  String _username = "";
  String? _profileImageUrl;

  // --- NEW: Pagination State Variables ---
  List<DocumentSnapshot> _caregivers = [];
  DocumentSnapshot? _lastDocument;
  bool _isFetchingCaregivers = false;
  bool _hasMore = true;
  static const int _fetchLimit = 50;

  @override
  void initState() {
    super.initState();
    _checkCaregiverStatus();
    _getUserFullName();
    _loadProfileImage();
    _fetchCaregivers(); // Initial fetch

    _animationController = AnimationController(duration: Duration(milliseconds: 0), vsync: this);
    widget.animationController.forward();

    controller = ScrollController(initialScrollOffset: 0.0);
    controller.addListener(_scrollListener);
  }

  @override
  void dispose() {
    controller.removeListener(_scrollListener);
    controller.dispose();
    super.dispose();
  }

  void _scrollListener() {
    // Extracted scroll logic for cleaner code
    var sliderImageHeight = MediaQuery.of(context).size.width * 1.3;
    if (controller.offset < 0) {
      _animationController.animateTo(0.0);
    } else if (controller.offset > 0.0 && controller.offset < sliderImageHeight) {
      if (controller.offset < ((sliderImageHeight / 1.5))) {
        _animationController.animateTo((controller.offset / sliderImageHeight));
      } else {
        _animationController.animateTo((sliderImageHeight / 1.5) / sliderImageHeight);
      }
    }
  }

  // --- NEW: Cursor-Based Pagination Logic ---
  Future<void> _fetchCaregivers() async {
    if (_isFetchingCaregivers || !_hasMore) return;

    setState(() {
      _isFetchingCaregivers = true;
    });

    try {
      Query query = FirebaseFirestore.instance
          .collection('caregiver-info')
          .where('active', isEqualTo: true)
          .limit(_fetchLimit);

      // If we have a last document, start after it to only get NEW data
      if (_lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      QuerySnapshot snapshot = await query.get();

      if (snapshot.docs.isNotEmpty) {
        _lastDocument = snapshot.docs.last;
        setState(() {
          _caregivers.addAll(snapshot.docs);
        });
      }

      // If we got fewer docs than the limit, there is no more data in the DB
      if (snapshot.docs.length < _fetchLimit) {
        setState(() {
          _hasMore = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching caregivers: $e");
    } finally {
      setState(() {
        _isFetchingCaregivers = false;
      });
    }
  }

  Future<void> _getUserFullName() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DocumentSnapshot doc = await FirebaseFirestore.instance.collection('Users').doc(user.uid).get();
    if (doc.exists) {
      setState(() {
        _username = (doc.data() as Map<String, dynamic>)['fullName'] ?? "";
      });
    }
  }

  Future<void> _checkCaregiverStatus() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('Users').doc(user.uid).get();
    if (userDoc.exists) {
      setState(() {
        _isCaregiver = (userDoc.data() as Map<String, dynamic>)['userType'] == 'giver';
      });
    }
  }

  Future<void> _loadProfileImage() async {
    final url = await _authService.loadProfileImage();
    setState(() {
      _profileImageUrl = url;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth > 900;

    // --- FIX: Using the `child` parameter of AnimatedBuilder ---
    // This prevents the entire Scaffold from rebuilding during scroll animations!
    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (BuildContext context, Widget? child) {
        return FadeTransition(
          opacity: widget.animationController,
          child: Transform(
            transform: Matrix4.translationValues(
              0.0,
              40 * (1.0 - widget.animationController.value),
              0.0,
            ),
            child: child, // Uses the pre-built child so it doesn't rebuild
          ),
        );
      },
      child: Scaffold(
        body: Padding(
          padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: MediaQuery.of(context).padding.top + 10,
              bottom: MediaQuery.of(context).padding.bottom),
          child: Column(
            children: [
              _buildHeader(context, user),
              SizedBox(height: 10),
              Expanded(
                child: ListView(
                  controller: controller, // Moved controller here
                  padding: EdgeInsets.zero,
                  children: [
                    _buildTopBanners(context, isTablet),
                    SizedBox(height: 30),
                    _buildRecommendedSectionHeader(context),
                    _buildCaregiverList(context, screenWidth, user),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header, Notification, and Banners remain largely the same, just slightly cleaned up
  Widget _buildHeader(BuildContext context, User? user) {
    // ... (Keep your existing _buildHeader code here) ...
    return Row(
      children: [
        ClipOval(
          child: _profileImageUrl != null
              ? CachedNetworkImage(
            imageUrl: _profileImageUrl!,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            placeholder: (context, url) => Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(width: 60, height: 60, color: Colors.grey[300]),
            ),
            errorWidget: (context, url, error) => Icon(Icons.error),
          )
              : Image.asset(ConstanceData.b26, width: 60, height: 60, fit: BoxFit.cover),
        ),
        SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Good Day!", style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12)),
            SizedBox(height: 5),
            Text(_username, style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
        Spacer(),
        _buildNotificationIcon(context, user),
      ],
    );
  }

  Widget _buildNotificationIcon(BuildContext context, User? user) {
    // ... (Keep your existing _buildNotificationIcon code here) ...
    return Stack(
      alignment: Alignment.topRight,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationApplicationScreen())),
            child: Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.isLightTheme ? Color.fromARGB(255, 231, 231, 231) : Colors.transparent,
                    blurRadius: 6.0, spreadRadius: 2.0, offset: Offset(0.0, 0.0),
                  )
                ],
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
              child: Center(child: Image.asset(ConstanceData.h7, height: 20)),
            ),
          ),
        ),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('notifications')
              .where('user_id', isEqualTo: user?.uid)
              .where('seen', isEqualTo: false)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox();
            int unseenCount = snapshot.data!.docs.length;
            return unseenCount > 0
                ? CircleAvatar(
              radius: 10, backgroundColor: Color(0xFFFA4169),
              child: Text(unseenCount.toString(), style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
            )
                : const SizedBox();
          },
        ),
      ],
    );
  }

  Widget _buildTopBanners(BuildContext context, bool isTablet) {
    // ... (Keep your existing _buildTopBanners code here) ...
    return SizedBox(
      height: 150,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildBanner(context, ConstanceData.h30, "Check out your saved caregivers \n", "My Favourites", HexColor("#FA4169"), HexColor("#6A104A"), () => Navigator.push(context, MaterialPageRoute(builder: (_) => MyFavoritesScreen()))),
          SizedBox(width: 20),
          _buildBanner(context, ConstanceData.h8, _isCaregiver ? "You need to update your caregiver profile" : "Setup your account profile.", _isCaregiver ? "Update Care Giver Profile" : "Update Profile", HexColor("#FE9870"), Colors.white, () => Navigator.push(context, MaterialPageRoute(builder: (_) => _isCaregiver ? UserDetailsPage() : MoreMyProfileScreen()))),
        ],
      ),
    );
  }

  Widget _buildBanner(BuildContext context, String image, String title, String btnText, Color btnColor, Color titleColor, VoidCallback onTap) {
    // ... (Keep your existing _buildBanner code here) ...
    return Stack(
      alignment: Alignment.center,
      children: [
        Image.asset(image, height: 150),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12, color: titleColor, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            InkWell(
              onTap: onTap,
              child: Container(
                height: 40, width: 180,
                decoration: BoxDecoration(color: btnColor, borderRadius: BorderRadius.all(Radius.circular(15))),
                child: Center(child: Text(btnText, textAlign: TextAlign.center, style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold))),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecommendedSectionHeader(BuildContext context) {
    // ... (Keep your existing _buildRecommendedSectionHeader code here) ...
    return Row(
      children: [
        Text("Recommended for You", style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
        Spacer(),
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FindScreen(animationController: _animationController, page: "1"))),
          child: Text("See All", style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12, color: Theme.of(context).primaryColor)),
        ),
        SizedBox(width: 5),
        Image.asset(AppTheme.isLightTheme ? ConstanceData.h9 : ConstanceData.dh9, height: 20),
      ],
    );
  }

  // --- FIX: List Builder no longer relies on a FutureBuilder ---
  Widget _buildCaregiverList(BuildContext context, double screenWidth, User? currentUser) {
    if (_caregivers.isEmpty && _isFetchingCaregivers) {
      return _buildSkeletonList();
    }

    if (_caregivers.isEmpty && !_isFetchingCaregivers) {
      return Center(child: Padding(padding: EdgeInsets.only(top: 50), child: Text("No caregivers found")));
    }

    if (screenWidth > 900) {
      return Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.only(top: 10),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              mainAxisExtent: 155,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _caregivers.length,
            itemBuilder: (context, index) {
              // Extracted list item to its own widget
              return CaregiverCard(doc: _caregivers[index], user: currentUser, isCompact: true);
            },
          ),
          if (_hasMore) _buildLoadMoreButton(),
        ],
      );
    } else {
      return Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: _caregivers.length,
            itemBuilder: (context, index) {
              return CaregiverCard(doc: _caregivers[index], user: currentUser, isCompact: false);
            },
          ),
          if (_hasMore) _buildLoadMoreButton(),
        ],
      );
    }
  }

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: _isFetchingCaregivers ? null : _fetchCaregivers,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: _isFetchingCaregivers
            ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text('Load More'),
      ),
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      key: ValueKey('skeleton'),
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.all(18.0),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(width: double.infinity, height: 150, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.all(Radius.circular(15)))),
          ),
        );
      },
    );
  }
}

// --- NEW: Extracted List Item Widget ---
// Extracting this prevents the expensive FutureBuilders (images/ratings) from rebuilding constantly
class CaregiverCard extends StatelessWidget {
  final DocumentSnapshot doc;
  final User? user;
  final bool isCompact;

  const CaregiverCard({Key? key, required this.doc, required this.user, required this.isCompact}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var data = doc.data() as Map<String, dynamic>;
    String userId = doc.id;
    String userUid = user?.uid ?? "";

    return Stack(
      alignment: Alignment.topLeft,
      children: [
        Padding(
          padding: EdgeInsets.all(isCompact ? 8 : 18),
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CaregiverProfileScollScreen(receiverUid: userId))),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.isLightTheme ? Color.fromARGB(255, 231, 231, 231) : Colors.transparent,
                    blurRadius: 6.0, spreadRadius: 2.0, offset: Offset(0.0, 0.0),
                  )
                ],
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
              child: Padding(
                padding: EdgeInsets.only(left: isCompact ? 10.0 : 5.0, top: isCompact ? 10.0 : 15.0, right: 10.0, bottom: isCompact ? 10.0 : 15.0),
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: data['verified'] == true ? CrossAxisAlignment.end : CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            if (!isCompact) ...[
                              Column(
                                children: [
                                  Visibility(visible: data['verified'] == true, child: Image.asset(ConstanceData.e02, height: 30)),
                                  data['verified'] == true ? SizedBox(height: 10) : SizedBox(height: 30),
                                  SizedBox(width: 30),
                                ],
                              ),
                              SizedBox(width: 30),
                            ],
                            if (isCompact) SizedBox(width: 65),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data['userInfo']['fullName'],
                                    maxLines: 1, overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: isCompact ? 11 : 12, fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: isCompact ? 4 : 10),
                                  _buildInfoRow(context, ConstanceData.e01, "Pref", data['availabilityData']['locationPreferences'], isCompact),
                                  SizedBox(height: isCompact ? 4 : 10),
                                  _buildInfoRow(context, ConstanceData.h15, "", data['userInfo']['address'], isCompact),
                                  SizedBox(height: isCompact ? 4 : 10),
                                  _buildHoursAndCareRow(context, data, isCompact),
                                  SizedBox(height: isCompact ? 4 : 10),
                                  _buildRatingRow(context, userId, isCompact),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    _buildFavoriteButton(userId, userUid),
                  ],
                ),
              ),
            ),
          ),
        ),
        _buildProfileImage(userId, isCompact),
      ],
    );
  }

  // (Helper methods _buildInfoRow, _buildHoursAndCareRow, _buildRatingRow, _buildFavoriteButton, _buildProfileImage go here.
  // They are identical to your original code, just moved inside this class).

  Widget _buildInfoRow(BuildContext context, String icon, String label, String value, bool isCompact) {
    return Row(
      children: [
        Image.asset(icon, height: isCompact ? 14 : 18),
        SizedBox(width: 5),
        if (label.isNotEmpty) ...[
          Text(label, style: Theme.of(context).textTheme.displayLarge!.copyWith(fontWeight: FontWeight.bold, fontSize: isCompact ? 8 : 10)),
          SizedBox(width: 5),
        ],
        Expanded(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: isCompact ? 8 : 10, color: Theme.of(context).disabledColor))),
      ],
    );
  }

  Widget _buildHoursAndCareRow(BuildContext context, Map<String, dynamic> data, bool isCompact) {
    return Row(
      children: [
        Image.asset(ConstanceData.b5, height: isCompact ? 14 : 18),
        SizedBox(width: 5),
        Text("${data['availabilityData']['workingHours']['start_time']} - ${data['availabilityData']['workingHours']['end_time']}", style: Theme.of(context).textTheme.displayLarge!.copyWith(fontWeight: FontWeight.bold, fontSize: isCompact ? 8 : 10)),
        SizedBox(width: 5),
        Expanded(child: Text("Care for ${data['userCare']['count']}", maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: isCompact ? 8 : 10, color: Theme.of(context).disabledColor))),
      ],
    );
  }

  Widget _buildRatingRow(BuildContext context, String userId, bool isCompact) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('user_feedback').where('caregiver_uid', isEqualTo: userId).orderBy('created_at', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Row(
            children: [
              Image.asset(ConstanceData.h16, height: isCompact ? 12 : 15),
              Text("0.0", style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: isCompact ? 10 : 12, fontWeight: FontWeight.bold)),
              Text(" (0)", style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: isCompact ? 10 : 12, color: Theme.of(context).disabledColor)),
            ],
          );
        }

        var remarks = snapshot.data!.docs;
        int totalRemarks = remarks.length;
        double totalRating = 0.0;
        for (var doc in remarks) {
          var remarkData = doc.data() as Map<String, dynamic>;
          if (remarkData.containsKey('rating')) {
            totalRating += (remarkData['rating'] as num).toDouble();
          }
        }
        double averageRating = totalRemarks > 0 ? totalRating / totalRemarks : 0.0;

        return Row(
          children: [
            Image.asset(ConstanceData.h16, height: isCompact ? 12 : 15),
            Text(averageRating.toStringAsFixed(1), style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: isCompact ? 10 : 12, fontWeight: FontWeight.bold)),
            Text(" ($totalRemarks)", style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: isCompact ? 10 : 12, color: Theme.of(context).disabledColor)),
          ],
        );
      },
    );
  }

  Widget _buildFavoriteButton(String caregiverId, String userUid) {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance.collection('favourites').where('favourite.uid', isEqualTo: userUid).where('favourite.caregiver_uid', isEqualTo: caregiverId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return SizedBox.shrink();
        bool isFavourite = snapshot.data!.docs.isNotEmpty;
        return StatefulBuilder(
          builder: (context, setState) {
            return GestureDetector(
              onTap: () async {
                if (isFavourite) {
                  var docId = snapshot.data!.docs.first.id;
                  await FirebaseFirestore.instance.collection('favourites').doc(docId).delete();
                } else {
                  await FirebaseFirestore.instance.collection('favourites').add({'favourite': {'uid': userUid, 'caregiver_uid': caregiverId}, 'created_at': FieldValue.serverTimestamp()});
                }
                setState(() => isFavourite = !isFavourite);
              },
              child: Image.asset(isFavourite ? ConstanceData.h33 : ConstanceData.h13, height: 20),
            );
          },
        );
      },
    );
  }

  Widget _buildProfileImage(String userId, bool isCompact) {
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref("users/$userId/status").onValue,
      builder: (context, statusSnap) {
        final isOnline = statusSnap.hasData && statusSnap.data!.snapshot.value == "online";
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('Users').doc(userId).get(),
          builder: (context, userSnap) {
            String? url;
            if (userSnap.hasData && userSnap.data!.exists) {
              final data = userSnap.data!.data() as Map<String, dynamic>;
              url = data['profileImageUrl'];
            }

            return Positioned(
              left: isCompact ? 15 : 0, top: isCompact ? 15 : 0,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  ClipOval(
                    child: url != null && url.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: url, width: isCompact ? 50 : 70, height: isCompact ? 50 : 70, fit: BoxFit.cover,
                      placeholder: (context, url) => Shimmer.fromColors(baseColor: Colors.grey[300]!, highlightColor: Colors.grey[100]!, child: Container(width: 50, height: 50, color: Colors.grey[300])),
                      errorWidget: (context, url, error) => Image.asset(ConstanceData.h10, width: 50, height: 50),
                    )
                        : Image.asset(ConstanceData.h10, width: isCompact ? 50 : 70, height: isCompact ? 50 : 70, fit: BoxFit.cover),
                  ),
                  if (isOnline) Padding(padding: const EdgeInsets.all(1), child: Image.asset(ConstanceData.h18, height: isCompact ? 15 : 20)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}