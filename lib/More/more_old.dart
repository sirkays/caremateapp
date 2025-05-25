// ignore_for_file: annotate_overrides, prefer_const_constructors, unnecessary_new, prefer_const_literals_to_create_immutables

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/More/85_more_my_post.dart';
import 'package:caremate/More/87_more_my_profile.dart';
import 'package:caremate/More/89_more_payment_method.dart';
import 'package:caremate/More/91_more_my_children.dart';
import 'package:caremate/More/93_more_Invite_friend.dart';
import 'package:caremate/auth/auth_service.dart';
import 'package:caremate/main.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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
  void initState() {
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

  loadingSliderDetail() async {
    setState(() {
      isLoadingSliderDetail = true;
    });
    await Future.delayed(const Duration(milliseconds: 700));
    setState(() {
      isLoadingSliderDetail = false;
    });
  }
  void logout()  {
    final auth = AuthService();
    auth.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OnBoardingScreen(),
      ),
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
                        top: MediaQuery.of(context).padding.top + 30,
                        bottom: MediaQuery.of(context).padding.bottom),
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
                              Image.asset(
                                ConstanceData.h6,
                                height: 50,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Marian Ramsey",
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    "lehieuds@gmail.com",
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                        fontSize: 12,
                                        color: Theme.of(context)
                                            .disabledColor),
                                  )
                                ],
                              ),
                              Spacer(),
                              Image.asset(
                                AppTheme.isLightTheme
                                    ? ConstanceData.b41
                                    : ConstanceData.db41,
                                height: 40,
                              )
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 40,
                        ),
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
                                    fontWeight: FontWeight.bold),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => MoreMyPostScreen(),
                                      ),
                                    );
                                  },
                                  child: com(ConstanceData.b42, "My Post")),
                              SizedBox(
                                height: 20,
                              ),
                              InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => MoreMyChildrenScreen(),
                                      ),
                                    );
                                  },
                                  child: com(ConstanceData.b43, "My Children")),
                              SizedBox(
                                height: 20,
                              ),
                              InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            MorePaymentMethodScreen(),
                                      ),
                                    );
                                  },
                                  child:
                                  com(ConstanceData.b44, "Payment Method")),
                              SizedBox(
                                height: 20,
                              ),
                              com(ConstanceData.b45, "Change the Care type"),
                              SizedBox(
                                height: 30,
                              ),
                              Text(
                                "Application",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              com(ConstanceData.b46, "Settings"),
                              SizedBox(
                                height: 20,
                              ),
                              com(ConstanceData.b47, "About Caren"),
                              SizedBox(
                                height: 20,
                              ),
                              com(ConstanceData.b48, "Help & FAQ"),
                              SizedBox(
                                height: 20,
                              ),
                              com(ConstanceData.b49, "Privacy of Policy"),
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                                children: [
                                  Image.asset(
                                    ConstanceData.b50,
                                    height: 40,
                                  ),
                                  SizedBox(
                                    width: 10,
                                  ),
                                  Text(
                                    "Switch to Dark Mode",
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                  Spacer(),
                                  CupertinoSwitch(
                                    value: isdark,
                                    activeColor: Theme.of(context).primaryColor,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        isdark = value!;
                                      });
                                      if (isdark) {
                                        MyApp.setCustomeTheme(context, 7);
                                      } else {
                                        MyApp.setCustomeTheme(context, 6);
                                      }
                                    },
                                  )
                                ],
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
                                            MoreInviteFriendScreen(),
                                      ),
                                    );
                                  },
                                  child: com(ConstanceData.b51,
                                      "Refer Friend & Family")),
                              SizedBox(
                                height: 20,
                              ),
                              InkWell(
                                onTap: () =>logout(),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      ConstanceData.b50,
                                      height: 40,
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Text(
                                      "Logout",
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),),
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

  Widget com(String img, String tex) {
    return Row(
      children: [
        Image.asset(
          img,
          height: 40,
        ),
        SizedBox(
          width: 10,
        ),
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
