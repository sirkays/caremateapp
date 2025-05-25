// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/home/33_create_job_post_step_6.dart';
import 'package:flutter/material.dart';

class CreateJobPostStep5Screen extends StatefulWidget {
  const CreateJobPostStep5Screen({super.key});

  @override
  State<CreateJobPostStep5Screen> createState() =>
      _CreateJobPostStep5ScreenState();
}

class _CreateJobPostStep5ScreenState extends State<CreateJobPostStep5Screen> {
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
                  Text("Step 5 of 7",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                          )),
                  SizedBox(
                    height: 10,
                  ),
                  Text("Qualifications",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 30,
                  ),
                  com("Available ASAP", ConstanceData.h44),
                  SizedBox(
                    height: 30,
                  ),
                  com("Has a car", ConstanceData.h45),
                  SizedBox(
                    height: 30,
                  ),
                  com("Comfortable with pets", ConstanceData.h45),
                  SizedBox(
                    height: 30,
                  ),
                  com("Will provide sick care", ConstanceData.h44),
                  SizedBox(
                    height: 30,
                  ),
                  com("None Smoking", ConstanceData.h45),
                  SizedBox(
                    height: 30,
                  ),
                  com("College educated", ConstanceData.h44),
                  SizedBox(
                    height: 30,
                  ),
                  com("Background Check", ConstanceData.h45),
                  SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ),
            MyButton(
                btnName: "Select Responsibilities",
                click: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateJobPostStep6Screen(),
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
