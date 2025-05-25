// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/home/26_create_Job_post_step_2.dart';
import 'package:flutter/material.dart';

class CreateJobPostStep1Screen extends StatefulWidget {
  const CreateJobPostStep1Screen({super.key});

  @override
  State<CreateJobPostStep1Screen> createState() =>
      _CreateJobPostStep1ScreenState();
}

class _CreateJobPostStep1ScreenState extends State<CreateJobPostStep1Screen> {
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
                  Text("Step 1 of 7",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                          )),
                  SizedBox(
                    height: 10,
                  ),
                  Text("Type of Care",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 10,
                  ),
                  Text("What kind of care are you looking for?",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                          )),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      com(ConstanceData.a6, "Occasional",
                          "     ex: Backup care      "),
                      Column(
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
                                ConstanceData.a7,
                                height: 50,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 15,
                          ),
                          Text("Regularly Scheduled",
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
                            "ex: After school",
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
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      com(ConstanceData.a8, "One Time", "ex:Upcoming event"),
                      com(ConstanceData.a9, "Nanny", "ex: Backup care"),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 25),
                        child: Column(
                          children: [
                            Container(
                              height: 100,
                              width: 100,
                              decoration: BoxDecoration(
                                color: AppTheme.isLightTheme
                                    ? HexColor("#F0F0F0")
                                    : HexColor("#2C2C2E"),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(30)),
                              ),
                              child: Center(
                                child: Image.asset(
                                  ConstanceData.a10,
                                  height: 50,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 15,
                            ),
                            Text(
                              "Need ASAP",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).disabledColor),
                            ),
                            SizedBox(
                              height: 5,
                            ),
                            Text(
                              "ex: Urgent event",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).disabledColor),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 40,
                  ),
                ],
              ),
            ),
            MyButton(
                btnName: "Frequency & Date",
                click: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateJobPostStep2Screen(),
                    ),
                  );
                })
          ],
        ),
      ),
    );
  }

  Widget com(String img, String tex, String tex2) {
    return Column(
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
              img,
              height: 50,
            ),
          ),
        ),
        SizedBox(
          height: 15,
        ),
        Text(
          tex,
          style: Theme.of(context).textTheme.displayLarge!.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).disabledColor),
        ),
        SizedBox(
          height: 5,
        ),
        Text(
          tex2,
          style: Theme.of(context)
              .textTheme
              .displayLarge!
              .copyWith(fontSize: 12, color: Theme.of(context).disabledColor),
        ),
      ],
    );
  }
}
