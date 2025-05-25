// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/home/29_3create_Job_post_step_3.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CreateJobPost2Screen extends StatefulWidget {
  const CreateJobPost2Screen({super.key});

  @override
  State<CreateJobPost2Screen> createState() => _CreateJobPost2ScreenState();
}

class _CreateJobPost2ScreenState extends State<CreateJobPost2Screen> {
  bool isdark = false;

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
                        ? ConstanceData.h36
                        : ConstanceData.dh36,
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
                  Text("About your child",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 15,
                  ),
                  Text(
                      "Your privacy is our biggest concern. We'll only tell caregivers how many children are in your family, and their age of children.",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                          )),
                  SizedBox(
                    height: 30,
                  ),
                  Text("Child Name",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                            color: Theme.of(context).disabledColor,
                          )),
                  SizedBox(
                    height: 5,
                  ),
                  Row(
                    children: [
                      Image.asset(
                        ConstanceData.h42,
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
                                fontSize: 12,
                              )),
                    ],
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Divider(),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Text("Save to My Children",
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
                    height: 30,
                  ),
                  Text("Age of Children",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          )),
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
                                  ? HexColor("#F0F0F0")
                                  : HexColor("#8E8E93"),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(30)),
                            ),
                            child: Center(
                              child: Image.asset(
                                ConstanceData.a12,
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
                                      color: Theme.of(context).disabledColor)),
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
                                  ? Theme.of(context).primaryColor
                                  : Theme.of(context).primaryColor,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(30)),
                            ),
                            child: Center(
                              child: Image.asset(
                                ConstanceData.a13,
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
                                      color: Theme.of(context).primaryColor)),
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
                                  : HexColor("#8E8E93"),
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
                                  : HexColor("#8E8E93"),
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
                            "             Age 6-10 yrs",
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
                                  : HexColor("#8E8E93"),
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateJobPost3in2Screen(),
                    ),
                  );
                }),
          ],
        ),
      ),
    );
  }
}
