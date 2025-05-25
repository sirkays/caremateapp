// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/home/32_create_job_post_step_5.dart';
import 'package:flutter/material.dart';

class CreateJobPostStep4Screen extends StatefulWidget {
  const CreateJobPostStep4Screen({super.key});

  @override
  State<CreateJobPostStep4Screen> createState() =>
      _CreateJobPostStep4ScreenState();
}

class _CreateJobPostStep4ScreenState extends State<CreateJobPostStep4Screen> {
  int pageNumber = 0;

  final PageController _pageController = PageController();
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
            Text("Step 4 of 7",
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
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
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
                  InkWell(
                    onTap: () {
                      setState(() {
                        _pageController.jumpToPage(0);
                        pageNumber = 0;
                      });
                    },
                    child: Container(
                      height: 45,
                      width: 160,
                      decoration: BoxDecoration(
                        color: pageNumber == 0
                            ? Theme.of(context).primaryColor
                            : AppTheme.isLightTheme
                                ? HexColor("#F0F0F0")
                                : HexColor("#8E8E93"),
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
                                  color: pageNumber == 0
                                      ? Colors.white
                                      : Theme.of(context).disabledColor),
                        ),
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        _pageController.jumpToPage(1);
                        pageNumber = 1;
                      });
                    },
                    child: Container(
                      height: 45,
                      width: 160,
                      decoration: BoxDecoration(
                        color: pageNumber == 1
                            ? Theme.of(context).primaryColor
                            : AppTheme.isLightTheme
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
                                    fontWeight: FontWeight.bold,
                                    color: pageNumber == 1
                                        ? Colors.white
                                        : AppTheme.isLightTheme
                                            ? Theme.of(context).disabledColor
                                            : Colors.white)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 30,
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (value) {},
                children: [
                  onBoardin1(),
                  onBoardin2(),
                ],
              ),
            ),
            SizedBox(
              height: 10,
            ),
            Text("Payment Type",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 20,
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
                          AppTheme.isLightTheme
                              ? ConstanceData.a20
                              : ConstanceData.da20,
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
              height: 55,
            ),
            // Expanded(child: SizedBox()),
            MyButton(
                btnName: "Select Qualifications",
                click: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateJobPostStep5Screen(),
                    ),
                  );
                })
          ],
        ),
      ),
    );
  }

  Widget onBoardin1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                    .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
        SizedBox(
          height: 5,
        ),
        Divider(),
        SizedBox(
          height: 15,
        ),
      ],
    );
  }

  Widget onBoardin2() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Form",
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
                    height: 25,
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Text("15",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(
                height: 5,
              ),
              Divider(),
              SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
        SizedBox(
          width: 10,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("To",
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
                    height: 25,
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Text("25",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(
                height: 5,
              ),
              Divider(),
              SizedBox(
                height: 20,
              ),
            ],
          ),
        )
      ],
    );
  }
}
