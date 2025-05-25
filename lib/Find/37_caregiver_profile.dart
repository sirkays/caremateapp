// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/38_caregiver_profile_scoll.dart';
import 'package:caremate/Find/42_caregiver_profile_gallery.dart';
import 'package:flutter/material.dart';

class CaregiverProfileScreen extends StatefulWidget {
  const CaregiverProfileScreen({super.key});

  @override
  State<CaregiverProfileScreen> createState() => _CaregiverProfileScreenState();
}

class _CaregiverProfileScreenState extends State<CaregiverProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Stack(
            alignment: Alignment.topCenter,
            children: [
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
                  AppTheme.isLightTheme
                      ? ConstanceData.e03
                      : ConstanceData.da32,
                  fit: BoxFit.fill,
                  width: MediaQuery.of(context).size.width,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: MediaQuery.of(context).padding.top + 20,
                    bottom: MediaQuery.of(context).padding.bottom + 16),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Image.asset(
                        ConstanceData.a23,
                        height: 40,
                      ),
                    ),
                    Spacer(),
                    InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (builder) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(15),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: AppTheme.isLightTheme
                                              ? Colors.white
                                              : HexColor("#2C2C2E"),
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(15)),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(20),
                                          child: Column(
                                            children: [
                                              InkWell(
                                                onTap: () {
                                                  showModalBottomSheet(
                                                    context: context,
                                                    builder: (builder) {
                                                      return Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .end,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(15),
                                                            child: Column(
                                                              children: [
                                                                Container(
                                                                  width: double
                                                                      .infinity,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: AppTheme.isLightTheme
                                                                        ? Colors
                                                                            .white
                                                                        : HexColor(
                                                                            "#2C2C2E"),
                                                                    borderRadius:
                                                                        BorderRadius.all(
                                                                            Radius.circular(15)),
                                                                  ),
                                                                  child:
                                                                      Padding(
                                                                    padding:
                                                                        const EdgeInsets.all(
                                                                            20),
                                                                    child:
                                                                        Column(
                                                                      children: [
                                                                        Text(
                                                                            "Request an Interview",
                                                                            style:
                                                                                Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                                                                        SizedBox(
                                                                          height:
                                                                              10,
                                                                        ),
                                                                        Divider(),
                                                                        SizedBox(
                                                                          height:
                                                                              10,
                                                                        ),
                                                                        Text(
                                                                            "Send a Message",
                                                                            style:
                                                                                Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                  height: 20,
                                                                ),
                                                                InkWell(
                                                                  onTap: () {
                                                                    Navigator.pop(
                                                                        context);
                                                                  },
                                                                  child:
                                                                      Container(
                                                                    height: 50,
                                                                    width: double
                                                                        .infinity,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: AppTheme.isLightTheme
                                                                          ? Colors
                                                                              .white
                                                                          : HexColor(
                                                                              "#2C2C2E"),
                                                                      borderRadius:
                                                                          BorderRadius.all(
                                                                              Radius.circular(15)),
                                                                    ),
                                                                    child:
                                                                        Center(
                                                                      child: Text(
                                                                          "Cancel",
                                                                          style: Theme.of(context)
                                                                              .textTheme
                                                                              .displayLarge!
                                                                              .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                                                                    ),
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                  height: 30,
                                                                )
                                                              ],
                                                            ),
                                                          )
                                                        ],
                                                      );
                                                    },
                                                  );
                                                },
                                                child: Text("Add to Favorite",
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displayLarge!
                                                        .copyWith(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold)),
                                              ),
                                              SizedBox(
                                                height: 10,
                                              ),
                                              Divider(),
                                              SizedBox(
                                                height: 10,
                                              ),
                                              Text("Share to…",
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .displayLarge!
                                                      .copyWith(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold)),
                                              SizedBox(
                                                height: 10,
                                              ),
                                              Divider(),
                                              SizedBox(
                                                height: 10,
                                              ),
                                              InkWell(
                                                onTap: () {
                                                  showModalBottomSheet(
                                                    context: context,
                                                    builder: (builder) {
                                                      return Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .end,
                                                        children: [
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(15),
                                                            child: Column(
                                                              children: [
                                                                Container(
                                                                  width: double
                                                                      .infinity,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: AppTheme.isLightTheme
                                                                        ? Colors
                                                                            .white
                                                                        : HexColor(
                                                                            "#2C2C2E"),
                                                                    borderRadius:
                                                                        BorderRadius.all(
                                                                            Radius.circular(15)),
                                                                  ),
                                                                  child:
                                                                      Padding(
                                                                    padding:
                                                                        const EdgeInsets.all(
                                                                            20),
                                                                    child:
                                                                        Column(
                                                                      children: [
                                                                        Text(
                                                                            "Request a Booking",
                                                                            style:
                                                                                Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                                                                        SizedBox(
                                                                          height:
                                                                              10,
                                                                        ),
                                                                        Divider(),
                                                                        SizedBox(
                                                                          height:
                                                                              10,
                                                                        ),
                                                                        Text(
                                                                            "Send a Message",
                                                                            style:
                                                                                Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                  height: 20,
                                                                ),
                                                                InkWell(
                                                                  onTap: () {
                                                                    Navigator.pop(
                                                                        context);
                                                                  },
                                                                  child:
                                                                      Container(
                                                                    height: 50,
                                                                    width: double
                                                                        .infinity,
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: AppTheme.isLightTheme
                                                                          ? Colors
                                                                              .white
                                                                          : HexColor(
                                                                              "#2C2C2E"),
                                                                      borderRadius:
                                                                          BorderRadius.all(
                                                                              Radius.circular(15)),
                                                                    ),
                                                                    child:
                                                                        Center(
                                                                      child: Text(
                                                                          "Cancel",
                                                                          style: Theme.of(context)
                                                                              .textTheme
                                                                              .displayLarge!
                                                                              .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                                                                    ),
                                                                  ),
                                                                ),
                                                                SizedBox(
                                                                  height: 30,
                                                                )
                                                              ],
                                                            ),
                                                          )
                                                        ],
                                                      );
                                                    },
                                                  );
                                                },
                                                child: Text("Report",
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displayLarge!
                                                        .copyWith(
                                                            fontSize: 14,
                                                            color: HexColor(
                                                                "#FA4169"))),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 20,
                                      ),
                                      InkWell(
                                        onTap: () {
                                          Navigator.pop(context);
                                        },
                                        child: Container(
                                          height: 50,
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: AppTheme.isLightTheme
                                                ? Colors.white
                                                : HexColor("#2C2C2E"),
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(15)),
                                          ),
                                          child: Center(
                                            child: Text("Cancel",
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .displayLarge!
                                                    .copyWith(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 30,
                                      )
                                    ],
                                  ),
                                )
                              ],
                            );
                          },
                        );
                      },
                      child: Image.asset(
                        ConstanceData.a33,
                        height: 40,
                      ),
                    ),
                    /*SizedBox(
                      width: 20,
                    ),
                    Image.asset(
                      ConstanceData.a24,
                      height: 40,
                    )*/
                  ],
                ),
              )
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(context).padding.bottom + 16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Edith Johnson",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      ConstanceData.h14,
                      height: 18,
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Text(
                      "23 . 6 yrs exp . Cared for 192 families",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 14,
                          ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                InkWell(
                  onTap: () {
                    /*Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CaregiverProfileScollScreen(),
                      ),
                    );*/
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 40,
                        width: 170,
                        decoration: BoxDecoration(
                          color: HexColor("#22B962"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Row(
                            children: [
                              Image.asset(
                                ConstanceData.a25,
                                height: 30,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text("Background Checked",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                        fontSize: 10,
                                        color: Colors.white,
                                      )),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 5,
                      ),
                      Container(
                        height: 40,
                        width: 100,
                        decoration: BoxDecoration(
                          color: HexColor("#73E6FF"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(5.0),
                          child: Row(
                            children: [
                              Image.asset(
                                ConstanceData.a26,
                                height: 30,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text("Pro",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                        fontSize: 10,
                                        color: Colors.white,
                                      )),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                SizedBox(
                  height: 15,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("SUMMARY",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12,
                                  color: Theme.of(context).primaryColor)),
                      Text("cALENDER",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12,
                                  color: Theme.of(context).disabledColor)),
                      Text("REVIEWS",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12,
                                  color: Theme.of(context).disabledColor)),
                    ],
                  ),
                ),
                SizedBox(
                  height: 5,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 30),
                  child: Row(
                    children: [
                      Container(
                          height: 2,
                          width: 40,
                          color: Theme.of(context).primaryColor),
                    ],
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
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
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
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
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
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
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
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
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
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
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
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
                com("Generally available mornings, afternoons, \nevernings, late night and weekends."),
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
                              borderRadius:
                                  BorderRadius.all(Radius.circular(15)),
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
                              borderRadius:
                                  BorderRadius.all(Radius.circular(15)),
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
                              borderRadius:
                                  BorderRadius.all(Radius.circular(15)),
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
                            .copyWith(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                    SizedBox(
                      width: 5,
                    ),
                    Text("Native speaker",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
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
                            .copyWith(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                    SizedBox(
                      width: 5,
                    ),
                    Text("Boston, NY",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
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
                            .copyWith(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                    SizedBox(
                      width: 5,
                    ),
                    Text("50 miles",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
                                  fontSize: 12,
                                )),
                    SizedBox(
                      height: 30,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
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
                  topLeft: Radius.circular(15), topRight: Radius.circular(15)),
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
                  Container(
                    height: 40,
                    width: 130,
                    decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.all(Radius.circular(15))),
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
                ],
              ),
            ),
          ),
          SizedBox(
            height: 10,
          ),
        ],
      ),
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
        Text(tex,
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 14,
                ))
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
}
