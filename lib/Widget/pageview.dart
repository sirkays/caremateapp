// ignore_for_file: deprecated_member_use, library_private_types_in_public_api, avoid_unnecessary_containers, sized_box_for_whitespace, constant_identifier_names, prefer_const_constructors, avoid_single_cascade_in_expression_statements, prefer_const_literals_to_create_immutables

import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/Find.dart';
import 'package:caremate/More/85_more_my_post.dart';
import 'package:caremate/More/more.dart';
import 'package:caremate/Splash/onboarding.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/home/caregiver_home.dart';
import 'package:caremate/home/home_screen1.dart';
import 'package:caremate/messages/Messages.dart';
import 'package:caremate/request/request.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../constance/Constance.dart';

class PageScreen extends StatefulWidget {
  const PageScreen({super.key});

  @override
  _PageScreenState createState() => _PageScreenState();
}

class _PageScreenState extends State<PageScreen> with TickerProviderStateMixin {
  late AnimationController animationController;
  late Widget indexView;
  late String userType = "hire";
  final auth = AuthService();

  BottomBarType bottomBarType = BottomBarType.home;

  void fetchUserType() async {
    if (mounted) {
      setState(() {
        // Move UI decision here to ensure latest userType
      });
    }
  }

  @override
  void initState() {
    animationController =
        AnimationController(duration: Duration(milliseconds: 300), vsync: this);
    //fetchUserType(); // Start fetching but don't wait
    indexView = HomeScreen(animationController: animationController);
    // Initial UI setup (optional placeholder)

    bottomBarType = BottomBarType.home; // Set the initial tab type to messages
    animationController..forward();
    super.initState();
  }

  void logout() {
    auth.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OnBoardingScreen(),
      ),
    );
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Scaffold(
        backgroundColor: AppTheme.getTheme().colorScheme.background,
        bottomNavigationBar: Container(
            height: 60 + MediaQuery.of(context).padding.bottom,
            child: getBottomBarUI(bottomBarType)),
        body: indexView,
      ),
    );
  }

  void tabClick(BottomBarType tabType) {
    if (tabType != bottomBarType) {
      bottomBarType = tabType;
      animationController.reverse().then((f) {
        if (tabType == BottomBarType.home) {
          setState(() {

            if (userType == "giver") {
              indexView = CareGiverHome(
                animationController: animationController,
              );
            } else {
              indexView = HomeScreen(
                animationController: animationController,
              );
            }
          });
        } else if (tabType == BottomBarType.find) {
          setState(() {
            indexView = FindScreen(
              animationController: animationController,
            );
          });
        } else if (tabType == BottomBarType.messages) {
          setState(() {
            indexView = MessagesScreen(
              animationController: animationController,
            );
          });
        } else if (tabType == BottomBarType.request) {
          setState(() {
            indexView = MoreMyPostScreen(page: "0");
          });
        } else if (tabType == BottomBarType.more) {
          setState(() {
            indexView = MoreScreen(
              animationController: animationController,
            );
          });
        }
      });
    }
  }

  Widget getBottomBarUI(BottomBarType tabType) {
    return Container(
      decoration: BoxDecoration(
        color:
            AppTheme.isLightTheme ? HexColor("#FFFFFF") : HexColor("#111827"),
        boxShadow: [
          BoxShadow(
            color: Colors.grey,
            blurRadius: 1,
            spreadRadius: 2,
            offset: Offset(5.0, 5.0),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          right: 24,
          left: 24,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () {
                tabClick(BottomBarType.home);
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    ConstanceData.h1,
                    color: tabType == BottomBarType.home
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).disabledColor,
                    height: 20,
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    "Home",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          color: tabType == BottomBarType.home
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).disabledColor,
                        ),
                  )
                ],
              ),
            ),
            InkWell(
              onTap: () {
                tabClick(BottomBarType.find);
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    ConstanceData.h2,
                    color: tabType == BottomBarType.find
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).disabledColor,
                    height: 20,
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    "Find",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          color: tabType == BottomBarType.find
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).disabledColor,
                        ),
                  )
                ],
              ),
            ),
            InkWell(
              onTap: () {
                tabClick(
                  BottomBarType.messages,
                );
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    ConstanceData.h3,
                    color: tabType == BottomBarType.messages
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).disabledColor,
                    height: 20,
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    "messages",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          color: tabType == BottomBarType.messages
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).disabledColor,
                        ),
                  )
                ],
              ),
            ),
            InkWell(
              onTap: () {
                tabClick(
                  BottomBarType.request,
                );
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    ConstanceData.h4,
                    color: tabType == BottomBarType.request
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).disabledColor,
                    height: 20,
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    "Request",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          color: tabType == BottomBarType.request
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).disabledColor,
                        ),
                  )
                ],
              ),
            ),
            InkWell(
              onTap: () {
                tabClick(BottomBarType.more);
                //logout();
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    ConstanceData.h5,
                    height: 20,
                    color: tabType == BottomBarType.more
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).disabledColor,
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    "More",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          color: tabType == BottomBarType.more
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).disabledColor,
                        ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum BottomBarType { home, find, messages, request, more }
