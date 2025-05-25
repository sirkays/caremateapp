// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/home/34_create_Job_post_step_7.dart';
import 'package:flutter/material.dart';

class CreateJobPostStep6Screen extends StatefulWidget {
  const CreateJobPostStep6Screen({super.key});

  @override
  State<CreateJobPostStep6Screen> createState() =>
      _CreateJobPostStep6ScreenState();
}

class _CreateJobPostStep6ScreenState extends State<CreateJobPostStep6Screen> {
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
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Text("Step 6 of 7",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                          )),
                  SizedBox(
                    height: 10,
                  ),
                  Text("Responsibilities",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 30,
                  ),
                  com("Driving the kids", ConstanceData.h45),
                  SizedBox(
                    height: 30,
                  ),
                  com("Homework help", ConstanceData.h44),
                  SizedBox(
                    height: 30,
                  ),
                  com("Prepares food", ConstanceData.h45),
                  SizedBox(
                    height: 30,
                  ),
                  com("Light housework", ConstanceData.h44),
                  SizedBox(
                    height: 30,
                  ),
                  com("Run errands", ConstanceData.h44),
                  SizedBox(
                    height: 30,
                  ),
                  com("Do laundry", ConstanceData.h44),
                  SizedBox(
                    height: 30,
                  ),
                  com("Sleep training", ConstanceData.h45),
                  SizedBox(
                    height: 30,
                  ),
                  com("Potty Training", ConstanceData.h45),
                  SizedBox(
                    height: 30,
                  ),
                  com("Will provide sick care", ConstanceData.h45),
                  SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ),
            MyButton(
                btnName: "Job Title and Detail",
                click: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateJobPostStep7Screen(),
                    ),
                  );
                })
          ],
        ),
      ),
    );
  }

  Widget com(String tex, String img) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(tex,
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 14,
                )),
        Image.asset(
          img,
          height: 25,
        )
      ],
    );
  }
}
