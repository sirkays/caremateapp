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
import 'package:firebase_database/firebase_database.dart';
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
  bool isLoadingSliderDetail = false;
  var sliderImageHieght = 0.0;
  final AuthService _authService = AuthService();
  bool _isCaregiver = false;
  String _username = "";
  String? _profileImageUrl;
  int _visibleCount = 10;
  bool _hasMore = true;

  Future<void> _loadMore() async {
    // This would typically check if more data exists, but for simplicity we'll just add 3 more
    setState(() {
      _visibleCount += 10;
    });
  }

  Future<void> _getUserFullName() async {
    User? user = FirebaseAuth.instance.currentUser;
    String? currentUserId = user?.uid;
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(currentUserId)
        .get();

    var snapshot = doc.data() as Map<String, dynamic>;
    _username = snapshot['fullName'];
  }

  Future<void> _checkCaregiverStatus() async {
    User? user = FirebaseAuth.instance.currentUser;
    String? currentUserId = user?.uid;

    if (currentUserId != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('caregiver-info')
          .doc(currentUserId)
          .get();
      DocumentSnapshot user_doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(currentUserId)
          .get();
      var snapshot = user_doc.data() as Map<String, dynamic>;
      /*setState(() {
        _isCaregiver = !doc.exists && snapshot['userType'] == 'giver';
      });*/
    }
  }

  void initState() {
    _checkCaregiverStatus();
    _getUserFullName();
    _loadProfileImage();

    _animationController =
        AnimationController(duration: Duration(milliseconds: 0), vsync: this);
    widget.animationController.forward();
    controller = ScrollController(initialScrollOffset: 0.0);

    controller.addListener(() {
      // ignore: unnecessary_null_comparison
      if (context != null) {
        if (controller.offset < 0) {
          _animationController.animateTo(0.0);
        } else if (controller.offset > 0.0 &&
            controller.offset < sliderImageHieght) {
          if (controller.offset < ((sliderImageHieght / 1.5))) {
            _animationController
                .animateTo((controller.offset / sliderImageHieght));
          } else {
            _animationController
                .animateTo((sliderImageHieght / 1.5) / sliderImageHieght);
          }
        }
      }
    });
    loadingSliderDetail();
    super.initState();
  }
  Future<void> _loadProfileImage() async {
    final url = await _authService.loadProfileImage();
    setState(() {
      _profileImageUrl = url;
    });
  }

  loadingSliderDetail() async {
    setState(() {
      isLoadingSliderDetail = true;
    });
    await Future.delayed(const Duration(milliseconds: 700));
    setState(() {
      isLoadingSliderDetail = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    sliderImageHieght = MediaQuery.of(context).size.width * 1.3;
    return AnimatedBuilder(
      animation: widget.animationController,
      builder: (BuildContext context, Widget? child) {
        return FadeTransition(
            opacity: widget.animationController,
            child: Transform(
                transform: new Matrix4.translationValues(
                  0.0,
                  40 * (1.0 - widget.animationController.value),
                  0.0,
                ),
                child: Scaffold(
                  body: Padding(
                    padding: EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: MediaQuery.of(context).padding.top + 10,
                        bottom: MediaQuery.of(context).padding.bottom),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            ClipOval(
                              child: _profileImageUrl != null
                                  ? CachedNetworkImage(
                                imageUrl: _profileImageUrl!,
                                width: 60, // Radius 30 * 2
                                height: 60,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Shimmer.fromColors(
                                  baseColor: Colors.grey[300]!,
                                  highlightColor: Colors.grey[100]!,
                                  child: Container(
                                    width: 60,
                                    height: 60,
                                    color: Colors.grey[300],
                                  ),
                                ),
                                errorWidget: (context, url, error) => Icon(Icons.error),
                              )
                                  : Image.asset(
                                ConstanceData.b26,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Good Day!",
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                          fontSize: 12,
                                        )),
                                SizedBox(
                                  height: 5,
                                ),
                                Text(_username,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Spacer(),
                            Stack(
                              alignment: Alignment.topRight,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              NotificationApplicationScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      height: 40,
                                      width: 40,
                                      decoration: BoxDecoration(
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppTheme.isLightTheme
                                                ? Color.fromARGB(
                                                    255, 231, 231, 231)
                                                : Colors.transparent,
                                            blurRadius: 6.0,
                                            spreadRadius: 2.0,
                                            offset: Offset(0.0, 0.0),
                                          )
                                        ],
                                        color: Theme.of(context).cardColor,
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(15)),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            ConstanceData.h7,
                                            height: 20,
                                          ),
                                        ],
                                      ),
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
                                    if (!snapshot.hasData) {
                                      return const SizedBox(); // Hide if no data
                                    }

                                    int unseenCount =
                                        snapshot.data!.docs.length;

                                    return unseenCount > 0
                                        ? CircleAvatar(
                                            radius: 10,
                                            backgroundColor: Color(0xFFFA4169),
                                            child: Text(
                                              unseenCount.toString(),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge!
                                                  .copyWith(
                                                    fontSize: 12,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          )
                                        : const SizedBox(); // Hide if no unseen notifications
                                  },
                                ),
                              ],
                            )
                          ],
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Expanded(
                          child: ListView(
                            padding: EdgeInsets.zero,
                            children: [
                              SizedBox(
                                height: 150,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Image.asset(
                                          ConstanceData.h30,
                                          height: 150,
                                        ),
                                        Column(
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "Check out your saved caregivers \n",
                                              textAlign: TextAlign.center,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayLarge!
                                                  .copyWith(
                                                fontSize: 12,
                                                color: HexColor("#6A104A"),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            SizedBox(
                                              height: 20,
                                            ),
                                            Container(
                                              height: 40,
                                              width: 180,
                                              decoration: BoxDecoration(
                                                color: HexColor("#FA4169"),
                                                borderRadius: BorderRadius.all(
                                                  Radius.circular(15),
                                                ),
                                              ),
                                              child: Center(
                                                  child: InkWell(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              MyFavoritesScreen(),
                                                        ),
                                                      );
                                                    },
                                                    child: Text(
                                                      "My Favourites",
                                                      textAlign: TextAlign.center,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .displayLarge!
                                                          .copyWith(
                                                        fontSize: 12,
                                                        color: Colors.white,
                                                        fontWeight:
                                                        FontWeight.bold,
                                                      ),
                                                    ),
                                                  )),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      width: 20,
                                    ),
                                    Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Image.asset(
                                          ConstanceData.h8,
                                          height: 150,
                                        ),
                                        _isCaregiver
                                            ? Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "You need to update your caregiver profile",
                                                    textAlign: TextAlign.center,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displayLarge!
                                                        .copyWith(
                                                          fontSize: 12,
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                                  SizedBox(
                                                    height: 20,
                                                  ),
                                                  InkWell(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              UserDetailsPage(),
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      height: 40,
                                                      width: 180,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            HexColor("#FE9870"),
                                                        borderRadius:
                                                            BorderRadius.all(
                                                          Radius.circular(15),
                                                        ),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          "Update Care Giver Profile",
                                                          textAlign:
                                                              TextAlign.center,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .displayLarge!
                                                                  .copyWith(
                                                                    fontSize:
                                                                        12,
                                                                    color: Colors
                                                                        .white,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                  ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "Setup your account profile.",
                                                    textAlign: TextAlign.center,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displayLarge!
                                                        .copyWith(
                                                          fontSize: 12,
                                                          color: Colors.white,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                  ),
                                                  SizedBox(
                                                    height: 20,
                                                  ),
                                                  InkWell(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              MoreMyProfileScreen(),
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      height: 40,
                                                      width: 180,
                                                      decoration: BoxDecoration(
                                                        color:
                                                            HexColor("#FE9870"),
                                                        borderRadius:
                                                            BorderRadius.all(
                                                          Radius.circular(15),
                                                        ),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          "Update Profile",
                                                          textAlign:
                                                              TextAlign.center,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .displayLarge!
                                                                  .copyWith(
                                                                    fontSize:
                                                                        12,
                                                                    color: Colors
                                                                        .white,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                  ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: 30,
                              ),
                              InkWell(
                                onTap: () {
                                  // Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(
                                  //     builder: (_) => MyFavoritesScreen(),
                                  //   ),
                                  // );
                                },
                                child: Row(
                                  children: [
                                    Text(
                                      "Recommended for You",
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Spacer(),
                                    InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => FindScreen(
                                                animationController:
                                                    _animationController,
                                                page: "1"),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        "See All",
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(
                                              fontSize: 12,
                                              color: Theme.of(context)
                                                  .primaryColor,
                                            ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 5,
                                    ),
                                    Image.asset(
                                      AppTheme.isLightTheme
                                          ? ConstanceData.h9
                                          : ConstanceData.dh9,
                                      height: 20,
                                    ),
                                  ],
                                ),
                              ),
                          FutureBuilder<QuerySnapshot>(
                            future: FirebaseFirestore.instance
                                .collection('caregiver-info')
                                .where('active', isEqualTo: true)
                                .limit(_visibleCount)
                                .get(),
                            builder: (context, snapshot) {
                              return AnimatedSwitcher(
                                duration: Duration(milliseconds: 300),
                                child: snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData
                                    ? _buildSkeletonList() /*Center(
                                  key: ValueKey('loading'),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(height: 100),
                                      CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                      ),
                                    ],
                                  ),
                                )*/
                                    : (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                                    ? Center(
                                  key: ValueKey('noData'),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(height: 150),
                                      Text("No caregivers found")
                                    ],
                                  ),
                                )
                                    : Builder(
                                  key: ValueKey('data'),
                                  builder: (context) {
                                    var caregivers = snapshot.data!.docs;
                                    _hasMore = caregivers.length == _visibleCount;

                                    return Column(
                                      children: [
                                        ListView.builder(
                                          shrinkWrap: true,
                                          physics: NeverScrollableScrollPhysics(),
                                          itemCount: caregivers.length,
                                          itemBuilder: (context, index) {
                                            var data = caregivers[index].data() as Map<String, dynamic>;
                                            String userId = caregivers[index].id;
                                            String userUid = _authService.getCurrentUser()!.uid;

                                            return Stack(
                                              alignment: Alignment.topLeft,
                                              children: [
                                                Padding(
                                                  padding:
                                                  const EdgeInsets.all(18),
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              CaregiverProfileScollScreen(
                                                                  receiverUid:
                                                                  userId),
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      width: double.infinity,
                                                      decoration: BoxDecoration(
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: AppTheme
                                                                .isLightTheme
                                                                ? Color.fromARGB(
                                                                255,
                                                                231,
                                                                231,
                                                                231)
                                                                : Colors
                                                                .transparent,
                                                            blurRadius: 6.0,
                                                            spreadRadius: 2.0,
                                                            offset:
                                                            Offset(0.0, 0.0),
                                                          )
                                                        ],
                                                        color: Theme.of(context)
                                                            .cardColor,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                15)),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                        const EdgeInsets.only(
                                                            left:5.0, top: 15.0, right: 10.0, bottom: 15.0),
                                                        child: Stack(
                                                          alignment:
                                                          Alignment.topRight,
                                                          children: [
                                                            Column(
                                                              children: [
                                                                Row(
                                                                  crossAxisAlignment: data[
                                                                  'verified'] ==
                                                                      true
                                                                      ? CrossAxisAlignment
                                                                      .end
                                                                      : CrossAxisAlignment
                                                                      .center,
                                                                  mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                                  children: [
                                                                    Column(
                                                                      children: [
                                                                        Visibility(
                                                                          visible:
                                                                          data['verified'] ==
                                                                              true,
                                                                          child:
                                                                          Column(
                                                                            children: [
                                                                              Image.asset(
                                                                                ConstanceData.e02,
                                                                                height: 30,
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        data['verified'] ==
                                                                            true
                                                                            ? SizedBox(
                                                                            height:
                                                                            10)
                                                                            : SizedBox(
                                                                            height: 30),
                                                                        SizedBox(
                                                                            width: 30)
                                                                        /*Image
                                                                            .asset(
                                                                          ConstanceData
                                                                              .h12,
                                                                          height:
                                                                          30,
                                                                        ),*/
                                                                      ],
                                                                    ),
                                                                    SizedBox(
                                                                        width:
                                                                        30),
                                                                    Column(
                                                                      crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                      children: [
                                                                        Text(
                                                                          data['userInfo']['fullName'].length >
                                                                              24
                                                                              ? "${data['userInfo']['fullName'].substring(0, 24)}..."
                                                                              : data['userInfo']['fullName'],
                                                                          style: Theme.of(context)
                                                                              .textTheme
                                                                              .displayLarge!
                                                                              .copyWith(
                                                                            fontSize: 12,
                                                                            fontWeight: FontWeight.bold,
                                                                          ),
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                            10),
                                                                        Row(
                                                                          children: [
                                                                            Image
                                                                                .asset(
                                                                              ConstanceData.e01,
                                                                              height:
                                                                              18,
                                                                            ),
                                                                            SizedBox(
                                                                                width: 5),
                                                                            Row(
                                                                              children: [
                                                                                Text(
                                                                                  "Preference",
                                                                                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                    fontWeight: FontWeight.bold,
                                                                                    fontSize: 10,
                                                                                  ),
                                                                                ),
                                                                                SizedBox(width: 5),
                                                                                Text(
                                                                                  "${data['availabilityData']['locationPreferences']}",
                                                                                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                    fontSize: 10,
                                                                                    color: Theme.of(context).disabledColor,
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                            10),
                                                                        Row(
                                                                          children: [
                                                                            Image
                                                                                .asset(
                                                                              ConstanceData.h15,
                                                                              height:
                                                                              18,
                                                                            ),
                                                                            SizedBox(
                                                                                width: 5),
                                                                            Text(
                                                                              data['userInfo']['address'].length > 35
                                                                                  ? "${data['userInfo']['address'].substring(0, 35)}..."
                                                                                  : data['userInfo']['address'],
                                                                              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                fontSize: 10,
                                                                                color: Theme.of(context).disabledColor,
                                                                              ),
                                                                            )
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                            10),
                                                                        Row(
                                                                          children: [
                                                                            Image
                                                                                .asset(
                                                                              ConstanceData.b5,
                                                                              height:
                                                                              18,
                                                                            ),
                                                                            SizedBox(
                                                                                width: 5),
                                                                            Text(
                                                                              "${data['availabilityData']['workingHours']['start_time']} - "
                                                                                  "${data['availabilityData']['workingHours']['end_time']}",
                                                                              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                fontWeight: FontWeight.bold,
                                                                                fontSize: 10,
                                                                              ),
                                                                            ),
                                                                            SizedBox(
                                                                                width: 5),
                                                                            Text(
                                                                              data['userCare']['count'].length > 5
                                                                                  ? "Care for ${data['userCare']['count'].substring(0, 4)}+"
                                                                                  : "Care for ${data['userCare']['count']}",
                                                                              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                fontSize: 10,
                                                                                color: Theme.of(context).disabledColor,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                            10),
                                                                        StreamBuilder<
                                                                            QuerySnapshot>(
                                                                          stream: FirebaseFirestore
                                                                              .instance
                                                                              .collection(
                                                                              'user_feedback')
                                                                              .where('caregiver_uid',
                                                                              isEqualTo: userId)
                                                                              .orderBy('created_at', descending: true)
                                                                              .snapshots(),
                                                                          builder:
                                                                              (context,
                                                                              snapshot) {
                                                                            if (snapshot.connectionState ==
                                                                                ConnectionState.waiting && !snapshot.hasData) {
                                                                              return Center(
                                                                                  child: Text(""));
                                                                            }
                                                                            if (!snapshot.hasData ||
                                                                                snapshot.data!.docs.isEmpty) {
                                                                              return Column(
                                                                                children: [
                                                                                  // Show default values if no reviews exist
                                                                                  Row(
                                                                                    children: [
                                                                                      Image.asset(ConstanceData.h16, height: 15),
                                                                                      Text("0.0",
                                                                                          style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                            fontSize: 12,
                                                                                            fontWeight: FontWeight.bold,
                                                                                          )),
                                                                                      Text(" ( 0 reviews)",
                                                                                          style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                            fontSize: 12,
                                                                                            color: Theme.of(context).disabledColor,
                                                                                          )),
                                                                                    ],
                                                                                  ),
                                                                                ],
                                                                              );
                                                                            }

                                                                            var remarks = snapshot
                                                                                .data!
                                                                                .docs;

                                                                            // Compute total count
                                                                            int totalRemarks =
                                                                                remarks.length;

                                                                            // Compute overall rating
                                                                            double
                                                                            totalRating =
                                                                            0.0;
                                                                            for (var doc
                                                                            in remarks) {
                                                                              var remarkData =
                                                                              doc.data() as Map<String, dynamic>;
                                                                              if (remarkData.containsKey('rating')) {
                                                                                totalRating += (remarkData['rating'] as num).toDouble();
                                                                              }
                                                                            }
                                                                            double averageRating = totalRemarks > 0
                                                                                ? totalRating / totalRemarks
                                                                                : 0.0;

                                                                            return Column(
                                                                              children: [
                                                                                // Display overall rating & total remarks
                                                                                Row(
                                                                                  children: [
                                                                                    Image.asset(ConstanceData.h16, height: 15),
                                                                                    Text(averageRating.toStringAsFixed(1),
                                                                                        style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                          fontSize: 12,
                                                                                          fontWeight: FontWeight.bold,
                                                                                        )),
                                                                                    Text(" ( $totalRemarks reviews)",
                                                                                        style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                          fontSize: 12,
                                                                                          color: Theme.of(context).disabledColor,
                                                                                        )),
                                                                                  ],
                                                                                ),
                                                                              ],
                                                                            );
                                                                          },
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                            FutureBuilder(
                                                              future: FirebaseFirestore
                                                                  .instance
                                                                  .collection(
                                                                  'favourites')
                                                                  .where(
                                                                  'favourite',
                                                                  isEqualTo: {
                                                                    'uid':
                                                                    userUid,
                                                                    'caregiver_uid':
                                                                    userId
                                                                  }).get(),
                                                              builder: (context,
                                                                  snapshot) {
                                                                if (snapshot
                                                                    .connectionState ==
                                                                    ConnectionState
                                                                        .waiting && !snapshot.hasData) {
                                                                  return SizedBox
                                                                      .shrink();
                                                                }
                                                                if (snapshot
                                                                    .hasData) {
                                                                  bool
                                                                  isFavourite =
                                                                      snapshot
                                                                          .data!
                                                                          .docs
                                                                          .isNotEmpty;
                                                                  return StatefulBuilder(
                                                                    builder: (context,
                                                                        setState) {
                                                                      return GestureDetector(
                                                                        onTap:
                                                                            () async {
                                                                          if (isFavourite) {
                                                                            if (snapshot
                                                                                .data!
                                                                                .docs
                                                                                .isNotEmpty) {
                                                                              var docId =
                                                                                  snapshot.data!.docs.first.id;
                                                                              await FirebaseFirestore.instance.collection('favourites').doc(docId).delete();
                                                                            }
                                                                          } else {
                                                                            await FirebaseFirestore
                                                                                .instance
                                                                                .collection('favourites')
                                                                                .add({
                                                                              'favourite':
                                                                              {
                                                                                'uid': userUid,
                                                                                'caregiver_uid': userId
                                                                              },
                                                                              'created_at':
                                                                              FieldValue.serverTimestamp(),
                                                                            });
                                                                          }
                                                                          setState(
                                                                                  () {
                                                                                isFavourite =
                                                                                !isFavourite;
                                                                              });
                                                                        },
                                                                        child: Image
                                                                            .asset(
                                                                          isFavourite
                                                                              ? ConstanceData.h33
                                                                              : ConstanceData.h13,
                                                                          height:
                                                                          20,
                                                                        ),
                                                                      );
                                                                    },
                                                                  );
                                                                }
                                                                return SizedBox
                                                                    .shrink();
                                                              },
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                StreamBuilder<DatabaseEvent>(
                                                  stream: FirebaseDatabase.instance
                                                      .ref("users/$userId/status")
                                                      .onValue,
                                                  builder: (context, statusSnap) {
                                                    final isOnline = statusSnap.hasData &&
                                                        statusSnap.data!.snapshot.value == "online";

                                                    return FutureBuilder<DocumentSnapshot>(
                                                      future: FirebaseFirestore.instance
                                                          .collection('Users')
                                                          .doc(userId)
                                                          .get(),
                                                      builder: (context, userSnap) {
                                                        final url = userSnap.hasData && userSnap.data!.exists
                                                            ? (userSnap.data!.data() as Map<String, dynamic>)['profileImageUrl'] as String?
                                                            : null;

                                                        return Stack(
                                                          alignment: Alignment.bottomRight,
                                                          children: [
                                                            ClipOval(
                                                              child: url != null && url.isNotEmpty
                                                                  ? CachedNetworkImage(
                                                                imageUrl: url,
                                                                width: 70,
                                                                height: 70,
                                                                fit: BoxFit.cover,
                                                                placeholder: (context, url) => Shimmer.fromColors(
                                                                  baseColor: Colors.grey[300]!,
                                                                  highlightColor: Colors.grey[100]!,
                                                                  child: Container(
                                                                    width: 70,
                                                                    height: 70,
                                                                    color: Colors.grey[300],
                                                                  ),
                                                                ),
                                                                errorWidget: (context, url, error) =>
                                                                    Image.asset(ConstanceData.h10, width: 70, height: 70),
                                                              )
                                                                  : Image.asset(
                                                                ConstanceData.h10,
                                                                width: 70,
                                                                height: 70,
                                                                fit: BoxFit.cover,
                                                              ),
                                                            ),
                                                            if (isOnline)
                                                              Padding(
                                                                padding: const EdgeInsets.all(1),
                                                                child: Image.asset(
                                                                  ConstanceData.h18,
                                                                  height: 20,
                                                                ),
                                                              ),
                                                          ],
                                                        );
                                                      },
                                                    );
                                                  },
                                                ),

                                              ],
                                            );
                                          },
                                        ),
                                        if (_hasMore)
                                          Padding(
                                            padding: EdgeInsets.all(16.0),
                                            child: ElevatedButton(
                                              onPressed: _loadMore,
                                              child: Text('Load More'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                              /*FutureBuilder<QuerySnapshot>(
                                future: FirebaseFirestore.instance
                                    .collection('caregiver-info')
                                    .where('active', isEqualTo: true)
                                    .get(),
                                builder: (context, snapshot) {
                                  return AnimatedSwitcher(
                                    duration: Duration(milliseconds: 300),
                                    child: snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData
                                        ? Center(
                                      key: ValueKey('loading'),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(height: 100),
                                          CircularProgressIndicator(
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                                          ),
                                        ],
                                      ),
                                    )
                                        : (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                                        ? Center(
                                      key: ValueKey('noData'),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(height: 150,),
                                          Text("No caregivers found")
                                        ],
                                      ),
                                    )
                                        : Builder(
                                      key: ValueKey('data'),
                                      builder: (context) {
                                        // Declare the caregivers variable here
                                        var caregivers = snapshot.data!.docs;
                                        return ListView.builder(
                                          shrinkWrap: true,
                                          physics: NeverScrollableScrollPhysics(),
                                          itemCount: caregivers.length,
                                          itemBuilder: (context, index) {
                                            var data = caregivers[index].data()
                                            as Map<String, dynamic>;
                                            String userId = caregivers[index].id;
                                            String userUid = _authService
                                                .getCurrentUser()!
                                                .uid; // Get the UID of the user

                                            return Stack(
                                              alignment: Alignment.topLeft,
                                              children: [
                                                Padding(
                                                  padding:
                                                  const EdgeInsets.all(18),
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) =>
                                                              CaregiverProfileScollScreen(
                                                                  receiverUid:
                                                                  userId),
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      width: double.infinity,
                                                      decoration: BoxDecoration(
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: AppTheme
                                                                .isLightTheme
                                                                ? Color.fromARGB(
                                                                255,
                                                                231,
                                                                231,
                                                                231)
                                                                : Colors
                                                                .transparent,
                                                            blurRadius: 6.0,
                                                            spreadRadius: 2.0,
                                                            offset:
                                                            Offset(0.0, 0.0),
                                                          )
                                                        ],
                                                        color: Theme.of(context)
                                                            .cardColor,
                                                        borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                15)),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                        const EdgeInsets.all(
                                                            15),
                                                        child: Stack(
                                                          alignment:
                                                          Alignment.topRight,
                                                          children: [
                                                            Column(
                                                              children: [
                                                                Row(
                                                                  crossAxisAlignment: data[
                                                                  'verified'] ==
                                                                      true
                                                                      ? CrossAxisAlignment
                                                                      .end
                                                                      : CrossAxisAlignment
                                                                      .center,
                                                                  mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                                  children: [
                                                                    Column(
                                                                      children: [
                                                                        Visibility(
                                                                          visible:
                                                                          data['verified'] ==
                                                                              true,
                                                                          child:
                                                                          Column(
                                                                            children: [
                                                                              Image.asset(
                                                                                ConstanceData.e02,
                                                                                height: 30,
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        data['verified'] ==
                                                                            true
                                                                            ? SizedBox(
                                                                            height:
                                                                            10)
                                                                            : SizedBox(
                                                                            height: 30),
                                                                        Image
                                                                            .asset(
                                                                          ConstanceData
                                                                              .h12,
                                                                          height:
                                                                          30,
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    SizedBox(
                                                                        width:
                                                                        30),
                                                                    Column(
                                                                      crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                      children: [
                                                                        Text(
                                                                          data['userInfo']['fullName'].length >
                                                                              24
                                                                              ? "${data['userInfo']['fullName'].substring(0, 24)}..."
                                                                              : data['userInfo']['fullName'],
                                                                          style: Theme.of(context)
                                                                              .textTheme
                                                                              .displayLarge!
                                                                              .copyWith(
                                                                            fontSize: 12,
                                                                            fontWeight: FontWeight.bold,
                                                                          ),
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                            10),
                                                                        Row(
                                                                          children: [
                                                                            Image
                                                                                .asset(
                                                                              ConstanceData.e01,
                                                                              height:
                                                                              18,
                                                                            ),
                                                                            SizedBox(
                                                                                width: 5),
                                                                            Row(
                                                                              children: [
                                                                                Text(
                                                                                  "Preference",
                                                                                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                    fontWeight: FontWeight.bold,
                                                                                    fontSize: 10,
                                                                                  ),
                                                                                ),
                                                                                SizedBox(width: 5),
                                                                                Text(
                                                                                  "${data['availabilityData']['locationPreferences']}",
                                                                                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                    fontSize: 10,
                                                                                    color: Theme.of(context).disabledColor,
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                            10),
                                                                        Row(
                                                                          children: [
                                                                            Image
                                                                                .asset(
                                                                              ConstanceData.h15,
                                                                              height:
                                                                              18,
                                                                            ),
                                                                            SizedBox(
                                                                                width: 5),
                                                                            Text(
                                                                              data['userInfo']['address'].length > 45
                                                                                  ? "${data['userInfo']['address'].substring(0, 45)}..."
                                                                                  : data['userInfo']['address'],
                                                                              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                fontSize: 10,
                                                                                color: Theme.of(context).disabledColor,
                                                                              ),
                                                                            )
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                            10),
                                                                        Row(
                                                                          children: [
                                                                            Image
                                                                                .asset(
                                                                              ConstanceData.b5,
                                                                              height:
                                                                              18,
                                                                            ),
                                                                            SizedBox(
                                                                                width: 5),
                                                                            Text(
                                                                              "${data['availabilityData']['workingHours']['start_time']} - "
                                                                                  "${data['availabilityData']['workingHours']['end_time']}",
                                                                              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                fontWeight: FontWeight.bold,
                                                                                fontSize: 10,
                                                                              ),
                                                                            ),
                                                                            SizedBox(
                                                                                width: 5),
                                                                            Text(
                                                                              data['userCare']['count'].length > 5
                                                                                  ? "Care for ${data['userCare']['count'].substring(0, 4)}+"
                                                                                  : "Care for ${data['userCare']['count']}",
                                                                              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                fontSize: 10,
                                                                                color: Theme.of(context).disabledColor,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                        SizedBox(
                                                                            height:
                                                                            10),
                                                                        StreamBuilder<
                                                                            QuerySnapshot>(
                                                                          stream: FirebaseFirestore
                                                                              .instance
                                                                              .collection(
                                                                              'user_feedback')
                                                                              .where('caregiver_uid',
                                                                              isEqualTo: userId)
                                                                              .orderBy('created_at', descending: true)
                                                                              .snapshots(),
                                                                          builder:
                                                                              (context,
                                                                              snapshot) {
                                                                            if (snapshot.connectionState ==
                                                                                ConnectionState.waiting && !snapshot.hasData) {
                                                                              return Center(
                                                                                  child: Text(""));
                                                                            }
                                                                            if (!snapshot.hasData ||
                                                                                snapshot.data!.docs.isEmpty) {
                                                                              return Column(
                                                                                children: [
                                                                                  // Show default values if no reviews exist
                                                                                  Row(
                                                                                    children: [
                                                                                      Image.asset(ConstanceData.h16, height: 15),
                                                                                      Text("0.0",
                                                                                          style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                            fontSize: 12,
                                                                                            fontWeight: FontWeight.bold,
                                                                                          )),
                                                                                      Text(" ( 0 reviews)",
                                                                                          style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                            fontSize: 12,
                                                                                            color: Theme.of(context).disabledColor,
                                                                                          )),
                                                                                    ],
                                                                                  ),
                                                                                ],
                                                                              );
                                                                            }

                                                                            var remarks = snapshot
                                                                                .data!
                                                                                .docs;

                                                                            // Compute total count
                                                                            int totalRemarks =
                                                                                remarks.length;

                                                                            // Compute overall rating
                                                                            double
                                                                            totalRating =
                                                                            0.0;
                                                                            for (var doc
                                                                            in remarks) {
                                                                              var remarkData =
                                                                              doc.data() as Map<String, dynamic>;
                                                                              if (remarkData.containsKey('rating')) {
                                                                                totalRating += (remarkData['rating'] as num).toDouble();
                                                                              }
                                                                            }
                                                                            double averageRating = totalRemarks > 0
                                                                                ? totalRating / totalRemarks
                                                                                : 0.0;

                                                                            return Column(
                                                                              children: [
                                                                                // Display overall rating & total remarks
                                                                                Row(
                                                                                  children: [
                                                                                    Image.asset(ConstanceData.h16, height: 15),
                                                                                    Text(averageRating.toStringAsFixed(1),
                                                                                        style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                          fontSize: 12,
                                                                                          fontWeight: FontWeight.bold,
                                                                                        )),
                                                                                    Text(" ( $totalRemarks reviews)",
                                                                                        style: Theme.of(context).textTheme.displayLarge!.copyWith(
                                                                                          fontSize: 12,
                                                                                          color: Theme.of(context).disabledColor,
                                                                                        )),
                                                                                  ],
                                                                                ),
                                                                              ],
                                                                            );
                                                                          },
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ],
                                                                ),
                                                              ],
                                                            ),
                                                            FutureBuilder(
                                                              future: FirebaseFirestore
                                                                  .instance
                                                                  .collection(
                                                                  'favourites')
                                                                  .where(
                                                                  'favourite',
                                                                  isEqualTo: {
                                                                    'uid':
                                                                    userUid,
                                                                    'caregiver_uid':
                                                                    userId
                                                                  }).get(),
                                                              builder: (context,
                                                                  snapshot) {
                                                                if (snapshot
                                                                    .connectionState ==
                                                                    ConnectionState
                                                                        .waiting && !snapshot.hasData) {
                                                                  return SizedBox
                                                                      .shrink();
                                                                }
                                                                if (snapshot
                                                                    .hasData) {
                                                                  bool
                                                                  isFavourite =
                                                                      snapshot
                                                                          .data!
                                                                          .docs
                                                                          .isNotEmpty;
                                                                  return StatefulBuilder(
                                                                    builder: (context,
                                                                        setState) {
                                                                      return GestureDetector(
                                                                        onTap:
                                                                            () async {
                                                                          if (isFavourite) {
                                                                            if (snapshot
                                                                                .data!
                                                                                .docs
                                                                                .isNotEmpty) {
                                                                              var docId =
                                                                                  snapshot.data!.docs.first.id;
                                                                              await FirebaseFirestore.instance.collection('favourites').doc(docId).delete();
                                                                            }
                                                                          } else {
                                                                            await FirebaseFirestore
                                                                                .instance
                                                                                .collection('favourites')
                                                                                .add({
                                                                              'favourite':
                                                                              {
                                                                                'uid': userUid,
                                                                                'caregiver_uid': userId
                                                                              },
                                                                              'created_at':
                                                                              FieldValue.serverTimestamp(),
                                                                            });
                                                                          }
                                                                          setState(
                                                                                  () {
                                                                                isFavourite =
                                                                                !isFavourite;
                                                                              });
                                                                        },
                                                                        child: Image
                                                                            .asset(
                                                                          isFavourite
                                                                              ? ConstanceData.h33
                                                                              : ConstanceData.h13,
                                                                          height:
                                                                          20,
                                                                        ),
                                                                      );
                                                                    },
                                                                  );
                                                                }
                                                                return SizedBox
                                                                    .shrink();
                                                              },
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                StreamBuilder<DatabaseEvent>(
                                                  stream: FirebaseDatabase.instance
                                                      .ref("users/$userId/status")
                                                      .onValue,
                                                  builder: (context, statusSnap) {
                                                    final isOnline = statusSnap.hasData &&
                                                        statusSnap.data!.snapshot.value == "online";

                                                    return FutureBuilder<DocumentSnapshot>(
                                                      future: FirebaseFirestore.instance
                                                          .collection('Users')
                                                          .doc(userId)
                                                          .get(),
                                                      builder: (context, userSnap) {
                                                        // Fallback to asset if we don't yet have a URL
                                                        ImageProvider imageProvider = AssetImage(ConstanceData.h10);

                                                        if (userSnap.hasData && userSnap.data!.exists) {
                                                          final data = userSnap.data!.data() as Map<String, dynamic>;
                                                          final url = data['profileImageUrl'] as String?;
                                                          if (url != null && url.isNotEmpty) {
                                                            imageProvider = NetworkImage(url);
                                                          }
                                                        }

                                                        return Stack(
                                                          alignment: Alignment.bottomRight,
                                                          children: [
                                                            // CircleAvatar now shows either the network image or your original asset
                                                            CircleAvatar(
                                                              radius: 35,
                                                              backgroundImage: imageProvider,
                                                            ),

                                                            // “Online” badge
                                                            if (isOnline)
                                                              Padding(
                                                                padding: const EdgeInsets.all(1),
                                                                child: Image.asset(
                                                                  ConstanceData.h18,
                                                                  height: 20,
                                                                ),
                                                              ),
                                                          ],
                                                        );
                                                      },
                                                    );
                                                  },
                                                ),

                                              ],
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),*/
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )));
      },
    );
  }
  Widget _buildSkeletonList() {
    return ListView.builder(
      key: ValueKey('skeleton'),
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: 3, // Show 3 skeleton cards
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.all(18.0),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile image skeleton
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Name skeleton
                          Container(
                            width: double.infinity,
                            height: 16,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          // Preference skeleton
                          Container(
                            width: 120,
                            height: 14,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10),
                          // Address skeleton
                          Container(
                            width: double.infinity,
                            height: 14,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10),
                          // Working hours skeleton
                          Container(
                            width: 180,
                            height: 14,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10),
                          // Rating skeleton
                          Container(
                            width: 100,
                            height: 14,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                    // Favorite icon skeleton
                    Container(
                      width: 20,
                      height: 20,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
