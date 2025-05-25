// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:flutter/material.dart';
import 'sign_up.dart';

class SignUpStep1Screen extends StatefulWidget {
  const SignUpStep1Screen({super.key});

  @override
  State<SignUpStep1Screen> createState() => _SignUpStep1ScreenState();
}

class _SignUpStep1ScreenState extends State<SignUpStep1Screen> {
  String choice = "giver";

  void setChoice(String setChoice)  {
    setState(() {
      choice = setChoice;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery.of(context).padding.top + 30,
            bottom: MediaQuery.of(context).padding.bottom + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Image.asset(
                AppTheme.isLightTheme ? ConstanceData.s4 : ConstanceData.ds4,
                height: 25,
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Text("Step 1 of 2",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 14,
                          )),
                  SizedBox(
                    height: 10,
                  ),
                  Text("Are you are care giver or want to hire one?",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 30,
                  ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        /*Column(
                          children: [
                            Container(
                              height: 100,
                              width: 100,
                              decoration: BoxDecoration(
                                color: AppTheme.isLightTheme
                                    ? Theme.of(context).primaryColor
                                    : Theme.of(context).primaryColor,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(30)),
                              ),
                              child: Center(
                                child: Image.asset(
                                  ConstanceData.s6,
                                  height: 50,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Text("Care Giver",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        fontSize: 16,
                                        color: Theme.of(context).primaryColor)),
                          ],
                        ),*/
                        com(
                              AppTheme.isLightTheme
                                  ? ConstanceData.caregiver
                                  : ConstanceData.caregiver,
                              "Care Giver","giver"),
                       com(
                              AppTheme.isLightTheme
                                  ? ConstanceData.hire_one
                                  : ConstanceData.hire_one,
                              "Hire One","hire"),
                      ],

                  ),
                  SizedBox(
                    height: 40,
                  ),
                  /*Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      com(
                          AppTheme.isLightTheme
                              ? ConstanceData.s8
                              : ConstanceData.ds8,
                          "Housekeeping"),
                      com(
                          AppTheme.isLightTheme
                              ? ConstanceData.s9
                              : ConstanceData.ds9,
                          "Special Needs"),
                    ],
                  ),
                  SizedBox(
                    height: 40,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      com(
                          AppTheme.isLightTheme
                              ? ConstanceData.s10
                              : ConstanceData.ds10,
                          "Tutoring"),
                      com(
                          AppTheme.isLightTheme
                              ? ConstanceData.s11
                              : ConstanceData.ds11,
                          "Senior Care"),
                    ],
                  )*/
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget com(String img, tex,userRole) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SignUpStep3Screen(role: userRole),
          ),
        );
      },
      child: Column(
        children: [
          Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
              color: AppTheme.isLightTheme
                  ? HexColor("#ffffff")
                  : HexColor("#2C2C2E"),
              borderRadius: BorderRadius.all(Radius.circular(30)),
            ),
            child: Center(
              child: Image.asset(
                img,
                height: 90,
              ),
            ),
          ),
          SizedBox(
            height: 10,
          ),
          Text(
            tex,
            style: Theme.of(context)
                .textTheme
                .displayLarge!
                .copyWith(fontSize: 16, color: Theme.of(context).disabledColor),
          ),
        ],
      ),
    );
  }
}
