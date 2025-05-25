// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Find/50_request_Interview_step_4.dart.dart';
import 'package:flutter/material.dart';

class RequestInterviewStep3Screen extends StatefulWidget {
  const RequestInterviewStep3Screen({super.key});

  @override
  State<RequestInterviewStep3Screen> createState() =>
      _RequestInterviewStep3ScreenState();
}

class _RequestInterviewStep3ScreenState
    extends State<RequestInterviewStep3Screen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Padding(
            padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: MediaQuery.of(context).padding.top + 20,
                bottom: MediaQuery.of(context).padding.bottom + 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      "Cancel",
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
                Text("Step 3 of 4",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                        )),
                SizedBox(
                  height: 10,
                ),
                Text("Hourly rate",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(
                  height: 10,
                ),
                Text(
                    "Let's skip the awkward money conversation, shall we? Caregivers know upfront what hourly rate you're offering for this job.",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(
                          fontSize: 12,
                        )),
                SizedBox(
                  height: 30,
                ),
                Container(
                  height: 45,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.isLightTheme
                        ? HexColor("#F0F0F0")
                        : HexColor("#8E8E93"),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        height: 45,
                        width: 160,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text(
                            "Fixed",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                          ),
                        ),
                      ),
                      Container(
                        height: 45,
                        width: 160,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? HexColor("#F0F0F0")
                              : HexColor("#8E8E93"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("Set Range",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: AppTheme.isLightTheme
                                          ? Theme.of(context).disabledColor
                                          : Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 30,
                ),
                Text("Enter hourly rate",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 14,
                          color: Theme.of(context).disabledColor,
                        )),
                SizedBox(
                  height: 10,
                ),
                Row(
                  children: [
                    Image.asset(
                      ConstanceData.a19,
                      height: 30,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Text("15",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 14, fontWeight: FontWeight.bold)),
                  ],
                ),
                SizedBox(
                  height: 5,
                ),
                Divider(),
                SizedBox(
                  height: 20,
                ),
                SizedBox(
                  height: 10,
                ),
                Text("Payment Type",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 16,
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
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: AppTheme.isLightTheme
                                ? HexColor("#F0F0F0")
                                : HexColor("#2C2C2E"),
                            borderRadius: BorderRadius.all(Radius.circular(30)),
                          ),
                          child: Center(
                            child: Image.asset(
                              ConstanceData.a20,
                              height: 50,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Text("Cash",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).disabledColor)),
                      ],
                    ),
                    Column(
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: AppTheme.isLightTheme
                                ? Theme.of(context).primaryColor
                                : Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.all(Radius.circular(30)),
                          ),
                          child: Center(
                            child: Image.asset(
                              ConstanceData.a21,
                              height: 50,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Text("Credit Card",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    color: Theme.of(context).primaryColor)),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  height: 90,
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
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Image.asset(
                    ConstanceData.h23,
                    height: 49,
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Edith Johnson",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 14, fontWeight: FontWeight.bold)),
                      SizedBox(
                        height: 5,
                      ),
                      Text("\$15-\$20/hr",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12,
                                  color: Theme.of(context).disabledColor))
                    ],
                  ),
                  Spacer(),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RequestInterviewStep4Screen(),
                        ),
                      );
                    },
                    child: Container(
                      height: 45,
                      width: 130,
                      decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(15))),
                      child: Center(
                        child: Text("Next",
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
        ],
      ),
    );
  }
}
