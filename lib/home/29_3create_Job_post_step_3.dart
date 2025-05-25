// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../constance/Constance.dart';

class CreateJobPost3in2Screen extends StatefulWidget {
  const CreateJobPost3in2Screen({super.key});

  @override
  State<CreateJobPost3in2Screen> createState() =>
      _CreateJobPost3in2ScreenState();
}

class _CreateJobPost3in2ScreenState extends State<CreateJobPost3in2Screen> {
  bool isdark = false;
  bool isdark1 = false;
  bool isdark2 = false;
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
                  "Save",
                  style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      fontSize: 12,
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(
              height: 30,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Text("Step 3 of 7",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                          )),
                  SizedBox(
                    height: 10,
                  ),
                  Text("About your Family",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 10,
                  ),
                   Text(
                      "Go ahead and brag! Tell caregivers about those cute kids of your to make it's great match. (Don't worrry, we'll never share your personal information elsewhere.)",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                          )),
                  SizedBox(
                    height: 30,
                  ),
                  Text("Children",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Image.asset(
                        ConstanceData.a17,
                        height: 20,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Text("John",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                      SizedBox(
                        width: 5,
                      ),
                      Text("Toddler",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 12,
                              )),
                      Spacer(),
                      Image.asset(
                        ConstanceData.a18,
                        height: 20,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Image.asset(
                        ConstanceData.a11,
                        height: 20,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Text("Add Child",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 14,
                                  color: Theme.of(context).primaryColor)),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text("Pets",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Text("Dogs",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 14,
                              )),
                      Spacer(),
                      CupertinoSwitch(
                        value: isdark,
                        activeColor: HexColor("#00D65B"),
                        onChanged: (bool? value) {
                          setState(() {
                            isdark = value!;
                          });
                        },
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Text("Cats",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 14,
                              )),
                      Spacer(),
                      CupertinoSwitch(
                        value: isdark1,
                        activeColor: HexColor("#00D65B"),
                        onChanged: (bool? value) {
                          setState(() {
                            isdark1 = value!;
                          });
                        },
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Text("Others",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 14,
                              )),
                      Spacer(),
                      CupertinoSwitch(
                        value: isdark2,
                        activeColor: HexColor("#00D65B"),
                        onChanged: (bool? value) {
                          setState(() {
                            isdark2 = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            MyButton(
                btnName: "Set Hourly Rate",
                click: () {
                  Navigator.pop(context);
                }),
          ],
        ),
      ),
    );
  }
}
