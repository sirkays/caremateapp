// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:flutter/material.dart';

class CaregiverProfileWriteReview extends StatefulWidget {
  const CaregiverProfileWriteReview({super.key});

  @override
  State<CaregiverProfileWriteReview> createState() =>
      _CaregiverProfileWriteReviewState();
}

class _CaregiverProfileWriteReviewState
    extends State<CaregiverProfileWriteReview> {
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
            Row(children: [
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
            ]),
            SizedBox(
              height: 20,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.a29
                            : ConstanceData.da29,
                        height: 25,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Edith was very warm and sweet with our 18 month old. Our daughter didn't cry when I left which was a great sign. She seemed happy and relaxed when I came home. We will definitely use again!",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 14,
                        ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "189/500",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 10,
                                color: Theme.of(context).disabledColor),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Divider(),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Will you rehire her?",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.b1
                            : ConstanceData.db2,
                        height: 25,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Text(
                        "Yes",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
                                  fontSize: 14,
                                ),
                      ),
                      SizedBox(
                        width: 70,
                      ),
                      Image.asset(
                        ConstanceData.b2,
                        height: 25,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Text(
                        "No",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
                                  fontSize: 14,
                                ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text(
                    "Punctual",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.b3
                        : ConstanceData.db3,
                    fit: BoxFit.fill,
                    width: MediaQuery.of(context).size.width,
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text(
                    "Dependable",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.b4
                        : ConstanceData.db4,
                    fit: BoxFit.fill,
                    width: MediaQuery.of(context).size.width,
                  )
                ],
              ),
            ),
            MyButton(btnName: "Submit Review", click: () {})
          ],
        ),
      ),
    );
  }
}
