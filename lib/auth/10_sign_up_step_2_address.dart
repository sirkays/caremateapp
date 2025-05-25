// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textFiealds2.dart';
import 'package:caremate/auth/12_sign_up_step_3_your_Information.dart';
import 'package:flutter/material.dart';

class SignUpStep2Screen extends StatefulWidget {
  const SignUpStep2Screen({super.key});

  @override
  State<SignUpStep2Screen> createState() => _SignUpStep2ScreenState();
}

class _SignUpStep2ScreenState extends State<SignUpStep2Screen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: InkWell(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Column(
          children: [
            Padding(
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
                      AppTheme.isLightTheme
                          ? ConstanceData.s4
                          : ConstanceData.ds4,
                      height: 25,
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text("Step 2 of 3",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 14,
                          )),
                  SizedBox(
                    height: 10,
                  ),
                  Text("Where do you need?",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 30,
                  ),
                  MyTextFieald2(
                      hintText: "Enter address or zip code",
                      prefixIcon: IconButton(
                        icon: Image.asset(
                          ConstanceData.s12,
                          height: 20,
                        ),
                        onPressed: () {},
                      ),
                      click: () {}),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Image.asset(
                        ConstanceData.s13,
                        height: 30,
                      ),
                      SizedBox(
                        width: 5,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Use current location",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).primaryColor)),
                          SizedBox(
                            height: 5,
                          ),
                          Text("150 Greene St, New York, NY 10012",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                    fontSize: 12,
                                  )),
                        ],
                      )
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Expanded(
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.s14
                        : ConstanceData.ds14,
                    fit: BoxFit.fill,
                    width: MediaQuery.of(context).size.width,
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(bottom: 40, left: 20, right: 20),
                    child: MyButton(
                        btnName: "Choose this location",
                        click: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SignUpStep3Screen(),
                            ),
                          );
                        }),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
