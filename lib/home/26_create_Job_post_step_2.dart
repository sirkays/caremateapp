// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/home/27_create_Job_post_step_3.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CreateJobPostStep2Screen extends StatefulWidget {
  const CreateJobPostStep2Screen({super.key});

  @override
  State<CreateJobPostStep2Screen> createState() =>
      _CreateJobPostStep2ScreenState();
}

class _CreateJobPostStep2ScreenState extends State<CreateJobPostStep2Screen> {
  bool isdark = false;
  bool isdark1 = false;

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
                  Text("Step 2 of 7",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                          )),
                  SizedBox(
                    height: 10,
                  ),
                  Text("Frequency & Date",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? HexColor("#F0F0F0")
                              : HexColor("#2C2C2E"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("S",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 14,
                                      color: Theme.of(context).disabledColor,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? HexColor("#F0F0F0")
                              : HexColor("#2C2C2E"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("M",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 14,
                                      color: Theme.of(context).disabledColor,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("T",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("W",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("T",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? HexColor("#F0F0F0")
                              : HexColor("#2C2C2E"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("F",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 14,
                                      color: Theme.of(context).disabledColor,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? HexColor("#F0F0F0")
                              : HexColor("#2C2C2E"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("S",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 14,
                                      color: Theme.of(context).disabledColor,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text("Start date",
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
                      Text("Tue, Otc 14",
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
                      Text("Start date is flexible",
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
                  Text("Start time",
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
                      Text("08:00",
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
                      Text("Start time is flexible",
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
                    height: 40,
                  ),
                  Row(
                    children: [
                      Text(
                        "Duration",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
                                  fontSize: 14,
                                ),
                      ),
                      Spacer(),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? Colors.white
                              : HexColor("#3A3A3C"),
                          border: Border.all(
                            color: AppTheme.isLightTheme
                                ? Theme.of(context).primaryColor
                                : HexColor("#3A3A3C"),
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              AppTheme.isLightTheme
                                  ? ConstanceData.h40
                                  : ConstanceData.dh40,
                              height: 20,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      Text(
                        "4",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? Colors.white
                              : HexColor("#3A3A3C"),
                          border: Border.all(
                            color: AppTheme.isLightTheme
                                ? Theme.of(context).primaryColor
                                : HexColor("#3A3A3C"),
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              AppTheme.isLightTheme
                                  ? ConstanceData.h41
                                  : ConstanceData.dh41,
                              height: 20,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ),
            MyButton(
                btnName: "About your Family",
                click: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateJobPostStep3Screen(),
                    ),
                  );
                }),
          ],
        ),
      ),
    );
  }
}
