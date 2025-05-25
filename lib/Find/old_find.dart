// ignore_for_file: annotate_overrides, prefer_const_constructors, unnecessary_new, prefer_const_literals_to_create_immutables, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/36_find_recommended_map_view.dart';
import 'package:caremate/Find/37_caregiver_profile.dart';
import 'package:flutter/material.dart';

class FindScreen extends StatefulWidget {
  final AnimationController animationController;

  const FindScreen({super.key, required this.animationController});

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> with TickerProviderStateMixin {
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
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 30,
                                ),
                                Text(
                                  "Find",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                                /*InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            FineRecommendedMapViewScreen(),
                                      ),
                                    );
                                  },
                                  child: Image.asset(
                                    AppTheme.isLightTheme
                                        ? ConstanceData.h32
                                        : ConstanceData.dh32,
                                    height: 25,
                                  ),
                                ),*/
                              ],
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Text("Recommended",
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).primaryColor,
                                    )),
                                /*Text("New Profile",
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                          fontSize: 12,
                                          color:
                                              Theme.of(context).disabledColor,
                                        )),*/
                                Text("Nearby",
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge!
                                        .copyWith(
                                      fontSize: 12,
                                      color:
                                      Theme.of(context).disabledColor,
                                    ))
                              ],
                            ),
                            SizedBox(
                              height: 5,
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 80),
                                  child: Container(
                                    height: 2,
                                    width: 40,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                )
                              ],
                            ),
                            SizedBox(
                              height: 30,
                            ),
                            Expanded(
                              child: ListView(
                                padding: EdgeInsets.zero,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              CaregiverProfileScreen(),
                                        ),
                                      );
                                    },
                                    child: Stack(
                                      alignment: Alignment.topLeft,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(18),
                                          child: Container(
                                            width: double.infinity,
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
                                              color:
                                              Theme.of(context).cardColor,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(15)),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(15),
                                              child: Stack(
                                                alignment: Alignment.topRight,
                                                children: [
                                                  Column(
                                                    children: [
                                                      Row(
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .end,
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        children: [
                                                          Column(
                                                            children: [
                                                              Image.asset(
                                                                ConstanceData
                                                                    .h11,
                                                                height: 30,
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Image.asset(
                                                                ConstanceData
                                                                    .h12,
                                                                height: 30,
                                                              ),
                                                            ],
                                                          ),
                                                          SizedBox(
                                                            width: 30,
                                                          ),
                                                          Column(
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                            children: [
                                                              Text(
                                                                  "Edith Johnson",
                                                                  style: Theme.of(
                                                                      context)
                                                                      .textTheme
                                                                      .displayLarge!
                                                                      .copyWith(
                                                                      fontSize:
                                                                      12,
                                                                      fontWeight:
                                                                      FontWeight.bold)),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h14,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "28 . 6 yrs paid experience",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h15,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "Boston,NY      2 miles",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                      fontSize:
                                                                      10,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h16,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "4.85",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                      fontWeight:
                                                                      FontWeight.bold,
                                                                      fontSize:
                                                                      10,
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "(215 reviews)",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .a30,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "\$15-\$20/hr",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                      fontWeight:
                                                                      FontWeight.bold,
                                                                      fontSize:
                                                                      10,
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "Cared for 192 families",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor),
                                                                  ),
                                                                ],
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                  Image.asset(
                                                    ConstanceData.h13,
                                                    height: 20,
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Stack(
                                          alignment: Alignment.bottomRight,
                                          children: [
                                            Padding(
                                              padding:
                                              const EdgeInsets.all(2.0),
                                              child: Image.asset(
                                                ConstanceData.h10,
                                                height: 80,
                                              ),
                                            ),
                                            Image.asset(
                                              ConstanceData.h18,
                                              height: 20,
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              CaregiverProfileScreen(),
                                        ),
                                      );
                                    },
                                    child: Stack(
                                      alignment: Alignment.topLeft,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(18),
                                          child: Container(
                                            width: double.infinity,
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
                                              color:
                                              Theme.of(context).cardColor,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(15)),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(15),
                                              child: Stack(
                                                alignment: Alignment.topRight,
                                                children: [
                                                  Column(
                                                    children: [
                                                      Row(
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .end,
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        children: [
                                                          Column(
                                                            children: [
                                                              Image.asset(
                                                                ConstanceData
                                                                    .h11,
                                                                height: 30,
                                                              ),
                                                              // SizedBox(
                                                              //   height: 10,
                                                              // ),
                                                              // Image.asset(
                                                              //   ConstanceData.h12,
                                                              //   height: 30,
                                                              // ),
                                                              SizedBox(
                                                                height: 30,
                                                              )
                                                            ],
                                                          ),
                                                          SizedBox(
                                                            width: 30,
                                                          ),
                                                          Column(
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                            children: [
                                                              Text(
                                                                  "Christina McLaughlin",
                                                                  style: Theme.of(
                                                                      context)
                                                                      .textTheme
                                                                      .displayLarge!
                                                                      .copyWith(
                                                                      fontSize:
                                                                      12,
                                                                      fontWeight:
                                                                      FontWeight.bold)),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h14,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "22 . 8 yrs paid experience",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h15,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "Rochester,    NY 2 miles",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                      fontSize:
                                                                      10,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h16,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "4.85",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                      fontWeight:
                                                                      FontWeight.bold,
                                                                      fontSize:
                                                                      10,
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "(215 reviews)",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .a30,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "\$15-\$20/hr",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                      fontWeight:
                                                                      FontWeight.bold,
                                                                      fontSize:
                                                                      10,
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "Cared for 192 families",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor),
                                                                  ),
                                                                ],
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                  Image.asset(
                                                    ConstanceData.h13,
                                                    height: 20,
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Stack(
                                          alignment: Alignment.bottomRight,
                                          children: [
                                            Padding(
                                              padding:
                                              const EdgeInsets.all(2.0),
                                              child: Image.asset(
                                                ConstanceData.h19,
                                                height: 80,
                                              ),
                                            ),
                                            Image.asset(
                                              ConstanceData.h18,
                                              height: 20,
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              CaregiverProfileScreen(),
                                        ),
                                      );
                                    },
                                    child: Stack(
                                      alignment: Alignment.topLeft,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(18),
                                          child: Container(
                                            width: double.infinity,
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
                                              color:
                                              Theme.of(context).cardColor,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(15)),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(15),
                                              child: Stack(
                                                alignment: Alignment.topRight,
                                                children: [
                                                  Column(
                                                    children: [
                                                      Row(
                                                        crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .end,
                                                        mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .start,
                                                        children: [
                                                          Column(
                                                            children: [
                                                              Image.asset(
                                                                ConstanceData
                                                                    .h11,
                                                                height: 30,
                                                              ),
                                                              SizedBox(
                                                                height: 30,
                                                              ),
                                                            ],
                                                          ),
                                                          SizedBox(
                                                            width: 30,
                                                          ),
                                                          Column(
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                            children: [
                                                              Text(
                                                                  "Harvey  McLaughlin",
                                                                  style: Theme.of(
                                                                      context)
                                                                      .textTheme
                                                                      .displayLarge!
                                                                      .copyWith(
                                                                      fontSize:
                                                                      12,
                                                                      fontWeight:
                                                                      FontWeight.bold)),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h14,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "23 . 9 yrs paid experience",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h15,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "Rochester, NY 2 miles",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                      fontSize:
                                                                      10,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h16,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "4.9",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                      fontWeight:
                                                                      FontWeight.bold,
                                                                      fontSize:
                                                                      10,
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "(104 reviews)",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor),
                                                                  ),
                                                                ],
                                                              ),
                                                              SizedBox(
                                                                height: 10,
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Image.asset(
                                                                    ConstanceData
                                                                        .h16,
                                                                    height: 18,
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "\$14-\$28/hr",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                      fontWeight:
                                                                      FontWeight.bold,
                                                                      fontSize:
                                                                      10,
                                                                    ),
                                                                  ),
                                                                  SizedBox(
                                                                    width: 5,
                                                                  ),
                                                                  Text(
                                                                    "Cared for 192 families",
                                                                    style: Theme.of(
                                                                        context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                        fontSize:
                                                                        10,
                                                                        color:
                                                                        Theme.of(context).disabledColor),
                                                                  ),
                                                                ],
                                                              )
                                                            ],
                                                          ),
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                  Image.asset(
                                                    ConstanceData.h33,
                                                    height: 20,
                                                  )
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Stack(
                                          alignment: Alignment.bottomRight,
                                          children: [
                                            Padding(
                                              padding:
                                              const EdgeInsets.all(2.0),
                                              child: Image.asset(
                                                ConstanceData.h26,
                                                height: 80,
                                              ),
                                            ),
                                            Image.asset(
                                              ConstanceData.h18,
                                              height: 20,
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(5),
                          child: Image.asset(
                            ConstanceData.h34,
                            height: 55,
                          ),
                        )
                      ],
                    ),
                  ),
                )));
      },
    );
  }
}
