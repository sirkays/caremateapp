import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/More/85_more_my_post.dart';
import 'package:caremate/More/87_more_my_profile.dart';
import 'package:caremate/More/91_more_my_children.dart';
import 'package:caremate/More/93_more_Invite_friend.dart';
import 'package:caremate/More/make_payment.dart';
import 'package:url_launcher/link.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/home/17_my%20_favorites.dart';
import 'package:caremate/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../Splash/onboarding.dart';

class MoreScreen extends StatefulWidget {
  final AnimationController animationController;

  const MoreScreen({super.key, required this.animationController});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> with TickerProviderStateMixin {
  bool isdark = false;
  late AnimationController _animationController;
  late ScrollController controller;
  bool isLoadingSliderDetail = false;
  var sliderImageHieght = 0.0;
  String? _profileImageUrl;
  String _username = "";
  String _email = "";
  String? _userType;
  bool _isLoadingUserType = true;

  // Cache for profile image
  static String? _cachedProfileImageUrl;

  void initState() {
    _getUserDetail();
    _loadProfileImage();
    _animationController = AnimationController(duration: Duration(milliseconds: 0), vsync: this);
    widget.animationController.forward();
    controller = ScrollController(initialScrollOffset: 0.0);

    controller.addListener(() {
      if (context != null) {
        if (controller.offset < 0) {
          _animationController.animateTo(0.0);
        } else if (controller.offset > 0.0 && controller.offset < sliderImageHieght) {
          if (controller.offset < ((sliderImageHieght / 1.5))) {
            _animationController.animateTo((controller.offset / sliderImageHieght));
          } else {
            _animationController.animateTo((sliderImageHieght / 1.5) / sliderImageHieght);
          }
        }
      }
    });
    loadingSliderDetail();
    super.initState();
    _fetchUserType();
  }

  Future<void> _launchURL(String link) async {
    final Uri url = Uri.parse(link);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  Future<void> _loadProfileImage() async {
    // Use cached image if available
    if (_cachedProfileImageUrl != null) {
      setState(() {
        _profileImageUrl = _cachedProfileImageUrl;
      });
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get();

    setState(() {
      _profileImageUrl = (doc.data()?['profileImageUrl'] as String?) ?? null;
      _cachedProfileImageUrl = _profileImageUrl; // Update cache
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

  Future<void> _fetchUserType() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get();

    if (mounted) {
      setState(() {
        _userType = doc.get('userType') as String?;
        _isLoadingUserType = false;
      });
    }
  }

  Future<void> _getUserDetail() async {
    User? user = FirebaseAuth.instance.currentUser;
    String? currentUserId = user?.uid;
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(currentUserId)
        .get();

    var snapshot = doc.data() as Map<String, dynamic>;
    _username = snapshot['fullName'];
    _email = snapshot['email'];
  }

  void logout() async {
    final auth = AuthService();
    await auth.signOut();

    var box = await Hive.openBox('userBox');
    await box.delete('userType');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => OnBoardingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    sliderImageHieght = MediaQuery.of(context).size.width * 1.3;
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
            child: Scaffold(
              body: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: MediaQuery.of(context).padding.top + 30,
                  bottom: MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MoreMyProfileScreen(),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          // Optimized profile image with caching and shimmer
                          _buildProfileAvatar(),
                          SizedBox(width: 10),

                          // CHANGE 1: Wrapped the Column in Expanded
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _username,
                                  // CHANGE 2: Added overflow handling
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  _email,
                                  // CHANGE 2: Added overflow handling
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor,
                                  ),
                                )
                              ],
                            ),
                          ),

                          // CHANGE 3: Removed Spacer() from here

                          Image.asset(
                            AppTheme.isLightTheme
                                ? ConstanceData.b41
                                : ConstanceData.db41,
                            height: 40,
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: 40),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          Text(
                            "My Details",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 20),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MoreMyPostScreen(),
                                ),
                              );
                            },
                            child: com(ConstanceData.b42, "Active Request"),
                          ),
                          if (!_isLoadingUserType && _userType == "hire") ...[
                            SizedBox(height: 20),
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MakePaymentScreen(),
                                  ),
                                );
                              },
                              child: com(ConstanceData.b44, "Subscriptions"),
                            ),
                            SizedBox(height: 20),
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MyFavoritesScreen(),
                                  ),
                                );
                              },
                              child: com(ConstanceData.star_fav, "Favourites"),
                            ),
                          ],
                          SizedBox(height: 20),
                          Text(
                            "Application",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 20),
                          InkWell(
                            onTap: () {
                              _launchURL('https://caremateapp.com/#about');
                            },
                            child: com(ConstanceData.caremate, "About Caremate"),
                          ),
                          SizedBox(height: 20),
                          InkWell(
                            onTap: () {
                              _launchURL('https://caremateapp.com/#contact');
                            },
                            child: com(ConstanceData.b48, "Help & FAQ"),
                          ),
                          SizedBox(height: 20),
                          InkWell(
                            onTap: () {
                              _launchURL('https://caremateapp.com/#privacy_policy');
                            },
                            child: com(ConstanceData.b49, "Privacy & Policy"),
                          ),
                          SizedBox(height: 20),
                          InkWell(
                            onTap: () => logout(),
                            child: Row(
                              children: [
                                Image.asset(
                                  ConstanceData.b50,
                                  height: 40,
                                ),
                                SizedBox(width: 10),
                                Text(
                                  "Logout",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildProfileAvatar() {
    return ClipOval(
      child: SizedBox(
        width: 80,
        height: 80,
        child: _profileImageUrl != null
            ? CachedNetworkImage(
          imageUrl: _profileImageUrl!,
          fit: BoxFit.cover,
          placeholder: (context, url) => Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              color: Colors.grey[300],
            ),
          ),
          errorWidget: (context, url, error) => Image.asset(
            ConstanceData.b26,
            fit: BoxFit.cover,
          ),
        )
            : Image.asset(
          ConstanceData.b26,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget com(String img, String tex) {
    return Row(
      children: [
        Image.asset(
          img,
          height: 40,
        ),
        SizedBox(width: 10),
        Text(
          tex,
          style: Theme.of(context).textTheme.displayLarge!.copyWith(
            fontSize: 14,
          ),
        ),
        Spacer(),
        Image.asset(
          AppTheme.isLightTheme ? ConstanceData.h9 : ConstanceData.dh9,
          height: 25,
        )
      ],
    );
  }
}