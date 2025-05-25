// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:flutter/material.dart';

class MoreMyChildrenAddScreen extends StatefulWidget {
  const MoreMyChildrenAddScreen({super.key});

  @override
  State<MoreMyChildrenAddScreen> createState() =>
      _MoreMyChildrenAddScreenState();
}

class _MoreMyChildrenAddScreenState extends State<MoreMyChildrenAddScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery.of(context).padding.top + 20,
            bottom: MediaQuery.of(context).padding.bottom + 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                Text(
                  "Add Child",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  width: 30,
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
                  Text(
                    "Your privacy is our biggest concern. We'll only tell Edith how many children are in your family, and their age of children.",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                        ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text(
                    "Child Name",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12, color: Theme.of(context).disabledColor),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    "Marry",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 40,
                  ),
                  Text(
                    "Age of Children",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.isLightTheme
                                  ? Theme.of(context).primaryColor
                                  : Theme.of(context).primaryColor,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(30)),
                            ),
                            child: Center(
                              child: Image.asset(
                                ConstanceData.b54,
                                height: 50,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          Text("Infant",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).primaryColor)),
                          SizedBox(
                            height: 5,
                          ),
                          Text(
                            "Age 0-11 month",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.isLightTheme
                                  ? HexColor("#F0F0F0")
                                  : HexColor("#2C2C2E"),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(30)),
                            ),
                            child: Center(
                              child: Image.asset(
                                ConstanceData.b55,
                                height: 50,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          Text("Toddler",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).disabledColor)),
                          SizedBox(
                            height: 5,
                          ),
                          Text(
                            "Age 1-3 yrs",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.isLightTheme
                                  ? HexColor("#F0F0F0")
                                  : HexColor("#2C2C2E"),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(30)),
                            ),
                            child: Center(
                              child: Image.asset(
                                ConstanceData.a14,
                                height: 50,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          Text("Pre-School",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).disabledColor)),
                          SizedBox(
                            height: 5,
                          ),
                          Text(
                            "Age 4-5 yrs",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    children: [
                      Column(
                        children: [
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.isLightTheme
                                  ? HexColor("#F0F0F0")
                                  : HexColor("#2C2C2E"),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(30)),
                            ),
                            child: Center(
                              child: Image.asset(
                                ConstanceData.a15,
                                height: 50,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          Text("Elementary",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).disabledColor)),
                          SizedBox(
                            height: 5,
                          ),
                          Text(
                            "  Age 6-10 yrs     ",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      Column(
                        children: [
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.isLightTheme
                                  ? HexColor("#F0F0F0")
                                  : HexColor("#2C2C2E"),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(30)),
                            ),
                            child: Center(
                              child: Image.asset(
                                ConstanceData.a16,
                                height: 50,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          Text("Junior-High",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).disabledColor)),
                          SizedBox(
                            height: 5,
                          ),
                          Text(
                            "Age 11+ yrs",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  )
                ],
              ),
            ),
            MyButton(
                btnName: "Add Child",
                click: () {
                  Navigator.pop(context);
                }),
          ],
        ),
      ),
    );
  }
}
