// ignore_for_file: prefer_const_constructors, use_build_context_synchronously, prefer_const_literals_to_create_immutables, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/42_caregiver_profile_gallery.dart';
import 'package:caremate/Find/46_caregiver_profile_write_review.dart';
import 'package:caremate/Find/47_request_Interview_step_1_plan.dart';
import 'package:flutter/material.dart';

class CaregiverProfileScollScreen extends StatefulWidget {
  const CaregiverProfileScollScreen({super.key});

  @override
  State<CaregiverProfileScollScreen> createState() =>
      _CaregiverProfileScollScreenState();
}

class _CaregiverProfileScollScreenState
    extends State<CaregiverProfileScollScreen> {
  int pageNumber = 0;

  final PageController _pageController = PageController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Add the image at the top of the screen
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CaregiverProfileGallery(),
                ),
              );
            },
            child: Image.asset(
              AppTheme.isLightTheme ? ConstanceData.e03 : ConstanceData.da32,
              fit: BoxFit.fill,
              width: MediaQuery.of(context).size.width,
            ),
          ),
          // Existing content
          Padding(
            padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: MediaQuery.of(context).padding.top + 20 + MediaQuery.of(context).size.height * 0.3, // Adjust the top padding to account for the image
                bottom: MediaQuery.of(context).padding.bottom + 16),
            child: Column(
              children: [
                /*Row(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.h31
                            : ConstanceData.dh31,
                        height: 25,
                      ),
                    ),
                    Spacer(),
                    Text(
                      "Edith Johnson",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    Spacer(),
                    Image.asset(
                      ConstanceData.h13,
                      height: 20,
                    ),
                    SizedBox(
                      width: 15,
                    ),
                    Image.asset(
                      AppTheme.isLightTheme
                          ? ConstanceData.a43
                          : ConstanceData.da43,
                      height: 20,
                    )
                  ],
                ),*/
                SizedBox(
                  height: 20,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            _pageController.jumpToPage(0);
                            pageNumber = 0;
                          });
                        },
                        child: Column(
                          children: [
                            Text("SUMMERY",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                    fontSize: 12,
                                    color: pageNumber == 0
                                        ? Theme.of(context).primaryColor
                                        : Theme.of(context).disabledColor)),
                            SizedBox(
                              height: 5,
                            ),
                            Container(
                                height: 2,
                                width: 40,
                                color: pageNumber == 0
                                    ? Theme.of(context).primaryColor
                                    : AppTheme.isLightTheme
                                    ? Colors.white
                                    : Colors.black),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _pageController.jumpToPage(1);
                            pageNumber = 1;
                          });
                        },
                        child: Column(
                          children: [
                            Text("CELENDER",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                  fontSize: 12,
                                  color: pageNumber == 1
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context).disabledColor,
                                )),
                            SizedBox(
                              height: 5,
                            ),
                            Container(
                                height: 2,
                                width: 40,
                                color: pageNumber == 1
                                    ? Theme.of(context).primaryColor
                                    : AppTheme.isLightTheme
                                    ? Colors.white
                                    : Colors.black),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _pageController.jumpToPage(2);
                            pageNumber = 2;
                          });
                        },
                        child: Column(
                          children: [
                            Text("REVIEWS",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                  fontSize: 12,
                                  color: pageNumber == 2
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context).disabledColor,
                                )),
                            SizedBox(
                              height: 5,
                            ),
                            Container(
                                height: 2,
                                width: 40,
                                color: pageNumber == 2
                                    ? Theme.of(context).primaryColor
                                    : AppTheme.isLightTheme
                                    ? Colors.white
                                    : Colors.black),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (value) {
                      setState(() {
                        pageNumber = value;
                      });
                    },
                    children: [
                      onBoardin1(),
                      onBoardin2(),
                      onBoardin3(),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
          // Bottom container
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.isLightTheme
                        ? Color.fromARGB(255, 231, 231, 231)
                        : Colors.transparent,
                    blurRadius: 6.0,
                    spreadRadius: 2.0,
                    offset: Offset(0.0, 0.0),
                  )
                ],
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("\$15-\$20/hr",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        SizedBox(
                          height: 5,
                        ),
                        Row(
                          children: [
                            Image.asset(
                              ConstanceData.h16,
                              height: 15,
                            ),
                            Text("  4.85",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                            Text("  (215 reviews)",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor)),
                          ],
                        )
                      ],
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RequestinterviewStep1PlanScreen(),
                          ),
                        );
                      },
                      child: Container(
                        height: 40,
                        width: 130,
                        decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius:
                            BorderRadius.all(Radius.circular(15))),
                        child: Center(
                          child: Text("Contact Her",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget onBoardin1() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.only(
                top: 16, bottom: MediaQuery.of(context).padding.bottom + 16),
            children: [
              Text("About me",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                height: 10,
              ),
              Text(
                  "FULL OF FUN!! I am high energy, and enjoy keeping up with the day to day adventures that children bring! I was a nanny for over 6 years and then decided to further my career in Early Childhood…",
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12,
                  )),
              SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text("Show more",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 14,
                        color: Theme.of(context).primaryColor,
                      )),
                  SizedBox(
                    width: 10,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a34
                        : ConstanceData.da34,
                    height: 20,
                  ),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              com("Accepts credit cards"),
              SizedBox(
                height: 10,
              ),
              com("Booked by 9 repeat families"),
              SizedBox(
                height: 10,
              ),
              com("56 bookings"),
              SizedBox(
                height: 10,
              ),
              com("Responds in 4 hours to booking"),
              SizedBox(
                height: 10,
              ),
              Divider(),
              SizedBox(
                height: 30,
              ),
              Text("Ratings",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text("\$15 - \$20 per hour",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 14,
                      )),
                  SizedBox(
                    width: 20,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  )
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text("\$17 - \$25 per hour",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 14,
                      )),
                  SizedBox(
                    width: 20,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  )
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text("\$25 - \$30 per hour",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 14,
                      )),
                  SizedBox(
                    width: 20,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  )
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text("\$30 - \$50 per hour",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 14,
                      )),
                  SizedBox(
                    width: 20,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a35
                        : ConstanceData.da35,
                    height: 20,
                  )
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Divider(),
              SizedBox(
                height: 30,
              ),
              Text("General Availability",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                height: 20,
              ),
              com("Generally available mornings, afternoons, evernings, late night and weekends."),
              SizedBox(
                height: 10,
              ),
              com("After school care"),
              SizedBox(
                height: 10,
              ),
              Divider(),
              SizedBox(
                height: 30,
              ),
              Text("Years or Experience",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                height: 20,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 10, right: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Container(
                          height: 60,
                          width: 60,
                          decoration: BoxDecoration(
                            color: HexColor("#53D0EC"),
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Center(
                            child: Text(
                              "6+",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text("Infant",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                              fontSize: 12,
                            )),
                        SizedBox(
                          height: 5,
                        ),
                        Text("Age 0-11 month",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 10,
                                color: Theme.of(context).disabledColor)),
                      ],
                    ),
                    Column(
                      children: [
                        Container(
                          height: 60,
                          width: 60,
                          decoration: BoxDecoration(
                            color: HexColor("#53D0EC"),
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Center(
                            child: Text(
                              "6+",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text("Toddler",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                              fontSize: 12,
                            )),
                        SizedBox(
                          height: 5,
                        ),
                        Text("Age 1-3 yrs",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 10,
                                color: Theme.of(context).disabledColor)),
                      ],
                    ),
                    Column(
                      children: [
                        Container(
                          height: 60,
                          width: 60,
                          decoration: BoxDecoration(
                            color: HexColor("#53D0EC"),
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Center(
                            child: Text(
                              "6+",
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge!
                                  .copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text("Pre-School",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                              fontSize: 12,
                            )),
                        SizedBox(
                          height: 5,
                        ),
                        Text("Age 4-5 yrs",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 10,
                                color: Theme.of(context).disabledColor)),
                      ],
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Divider(),
              SizedBox(
                height: 30,
              ),
              Text("Special Experience",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                height: 20,
              ),
              com("Asperger syndrome/Autism"),
              SizedBox(
                height: 10,
              ),
              com("Tourette syndrome"),
              SizedBox(
                height: 10,
              ),
              com("Physically challenged"),
              SizedBox(
                height: 10,
              ),
              com("Diabetes"),
              SizedBox(
                height: 10,
              ),
              com("Diabetes"),
              SizedBox(
                height: 10,
              ),
              com("ADHD"),
              SizedBox(
                height: 10,
              ),
              com("Behavior challenged"),
              SizedBox(
                height: 10,
              ),
              com("Food allergies"),
              SizedBox(
                height: 10,
              ),
              Divider(),
              SizedBox(
                height: 30,
              ),
              Text("Trust and Safety",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                height: 20,
              ),
              sem(ConstanceData.a25, "Background Check"),
              SizedBox(
                height: 20,
              ),
              sem(ConstanceData.a36, "Vehicle records check"),
              SizedBox(
                height: 20,
              ),
              sem(ConstanceData.a37, "First aid certification"),
              SizedBox(
                height: 20,
              ),
              sem(ConstanceData.a38, "CPR certification"),
              SizedBox(
                height: 10,
              ),
              Divider(),
              SizedBox(
                height: 30,
              ),
              Text("Education",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                height: 10,
              ),
              Text("Astronomy & Physics",
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12,
                  )),
              SizedBox(
                height: 10,
              ),
              Text("Graduated from University of Arizona\n2017",
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      fontSize: 12, color: Theme.of(context).disabledColor)),
              SizedBox(
                height: 10,
              ),
              Divider(),
              SizedBox(
                height: 30,
              ),
              Text("Others",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text("English:",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
                  SizedBox(
                    width: 5,
                  ),
                  Text("Native speaker",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12,
                      )),
                ],
              ),
              SizedBox(
                height: 20,
              ),
              Text("Languages:",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
              SizedBox(
                width: 5,
              ),
              Text("Ameriacan Sign Language, Spanish",
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12,
                  )),
              SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text("Lives in:",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
                  SizedBox(
                    width: 5,
                  ),
                  Text("Boston, NY",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12,
                      )),
                ],
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text("Willing to work within:",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
                  SizedBox(
                    width: 5,
                  ),
                  Text("50 miles",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12,
                      )),
                ],
              ),
              SizedBox(
                height: 80,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget onBoardin2() {
    return ListView(
      children: [
        Image.asset(
          AppTheme.isLightTheme ? ConstanceData.a41 : ConstanceData.da41,
          width: MediaQuery.of(context).size.width,
          fit: BoxFit.fill,
        ),
        SizedBox(
          height: 20,
        ),
        Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 16),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      SizedBox(
                        height: 30,
                      ),
                      Text("Sun",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                            fontSize: 12,
                          )),
                      SizedBox(
                        height: 5,
                      ),
                      Text("5",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("SEPTEMBER 30 - OCTOBER 6 ",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 10,
                                color: Theme.of(context).disabledColor)),
                        SizedBox(
                          height: 10,
                        ),
                        com2("Available", "08:00 - 11:00 "),
                        SizedBox(
                          height: 10,
                        ),
                        com2("13:30-18:00", "08:00 - 11:00 ")
                      ],
                    ),
                  )
                ],
              ),
              SizedBox(
                height: 30,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      SizedBox(
                        height: 30,
                      ),
                      Text("Mon",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                            fontSize: 12,
                          )),
                      SizedBox(
                        height: 5,
                      ),
                      Text("7",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("OCTOBER 7 - 13",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 10,
                                color: Theme.of(context).disabledColor)),
                        SizedBox(
                          height: 10,
                        ),
                        com2("Available", "08:00 - 11:00 "),
                      ],
                    ),
                  )
                ],
              ),
              SizedBox(
                height: 30,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      SizedBox(
                        height: 30,
                      ),
                      Text("TUE",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                            fontSize: 12,
                          )),
                      SizedBox(
                        height: 5,
                      ),
                      Text("8",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  SizedBox(
                    width: 20,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("SEPTEMBER 30 - OCTOBER 6 ",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 10,
                                color: Theme.of(context).disabledColor)),
                        SizedBox(
                          height: 10,
                        ),
                        com2("Available", "08:00 - 11:00 "),
                        SizedBox(
                          height: 10,
                        ),
                        com2("13:30-18:00", "08:00 - 11:00 ")
                      ],
                    ),
                  )
                ],
              ),
              SizedBox(
                height: 70,
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget onBoardin3() {
    return ListView(
      padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top,
          bottom: MediaQuery.of(context).padding.bottom + 16),
      children: [
        Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.a44
                            : ConstanceData.da44,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Text("Would rehire",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                            fontSize: 12,
                          ))
                    ],
                  ),
                ),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.a45
                            : ConstanceData.da45,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Text("Punctual",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                            fontSize: 12,
                          ))
                    ],
                  ),
                ),
                SizedBox(
                  width: 20,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.a46
                            : ConstanceData.da46,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Text("Dependable",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                            fontSize: 12,
                          ))
                    ],
                  ),
                )
              ],
            ),
            SizedBox(
              height: 20,
            ),
            Divider(),
            SizedBox(
              height: 30,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Reviews",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(
                      height: 5,
                    ),
                    Row(
                      children: [
                        Image.asset(
                          ConstanceData.h16,
                          height: 15,
                        ),
                        Text("  4.85",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                        Text("  (215 reviews)",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).disabledColor)),
                      ],
                    )
                  ],
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CaregiverProfileWriteReview(),
                      ),
                    );
                  },
                  child: Container(
                    height: 40,
                    width: 140,
                    decoration: BoxDecoration(
                        color: HexColor("#FE9870"),
                        borderRadius: BorderRadius.all(Radius.circular(15))),
                    child: Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: Row(
                        children: [
                          Image.asset(
                            ConstanceData.a47,
                            height: 20,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text("Write a Review",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                fontSize: 12,
                                color: Colors.white,
                              )),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 30,
            ),
            com3(ConstanceData.a48, "Bertha Reid", "4.85", "Sep 18 2019"),
            SizedBox(
              height: 30,
            ),
            com3(
                ConstanceData.a49, "Matthew Christensen", "5.0", "Sep 10 2019"),
            SizedBox(
              height: 80,
            ),
          ],
        ),
      ],
    );
  }

  Widget com(String tex) {
    return Row(
      children: [
        CircleAvatar(
          radius: 3,
          backgroundColor: AppTheme.isLightTheme ? Colors.black : Colors.white,
        ),
        SizedBox(
          width: 10,
        ),
        Expanded(
          child: Text(tex,
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                fontSize: 14,
              )),
        )
      ],
    );
  }

  Widget sem(String img, String tex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Image.asset(
          img,
          height: 40,
        ),
        SizedBox(
          width: 10,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tex,
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 5,
            ),
            Text("Completed",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 10, color: Theme.of(context).disabledColor))
          ],
        )
      ],
    );
  }

  Widget com2(String tex1, String tex2) {
    return Container(
      decoration: BoxDecoration(
        color:
        AppTheme.isLightTheme ? HexColor("#D6FFE7") : HexColor("#3A3A3C"),
        borderRadius: BorderRadius.all(
          Radius.circular(15),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tex1,
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: HexColor("#0EAD69"))),
                SizedBox(
                  height: 5,
                ),
                Text(tex2,
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 12, color: HexColor("#0EAD69"))),
              ],
            ),
            Spacer(),
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: AppTheme.isLightTheme
                    ? Colors.white
                    : Theme.of(context).primaryColor,
                borderRadius: BorderRadius.all(
                  Radius.circular(15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.a42
                        : ConstanceData.da42,
                    height: 30,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget com3(String img, String tex1, String tex2, String tex3) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Row(
              children: [
                Image.asset(
                  img,
                  height: 50,
                ),
                SizedBox(
                  width: 20,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tex1,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    SizedBox(
                      height: 5,
                    ),
                    Row(
                      children: [
                        Image.asset(
                          ConstanceData.h16,
                          height: 15,
                        ),
                        Text(tex2,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                )
              ],
            ),
            Text(tex3,
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12, color: Theme.of(context).disabledColor)),
          ],
        ),
        SizedBox(
          height: 15,
        ),
        Text(
            "She was very warm and sweet with our 18 month old. Our daughter didn't cry when I left which was a great sign. She seemed happy and relaxed when I came home. We will definitely use again!",
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
              fontSize: 14,
            )),
        SizedBox(
          height: 20,
        ),
        Row(
          children: [
            Text("Reply",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 14, color: Theme.of(context).primaryColor)),
            SizedBox(
              width: 50,
            ),
            Text("Report",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 14, color: Theme.of(context).disabledColor)),
            Spacer(),
            Image.asset(
              ConstanceData.h13,
              height: 20,
            )
          ],
        ),
      ],
    );
  }
}
