// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textFiealds.dart';
import 'package:caremate/auth/13_sign_up_success.dart';
import 'package:flutter/material.dart';

class SignUpStep3Screen extends StatefulWidget {
  const SignUpStep3Screen({super.key});

  @override
  State<SignUpStep3Screen> createState() => _SignUpStep3ScreenState();
}

class _SignUpStep3ScreenState extends State<SignUpStep3Screen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: MediaQuery.of(context).padding.top + 30,
            bottom: MediaQuery.of(context).padding.bottom + 16),
        child: InkWell(
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
          },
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
                    Text("Step 3 of 3",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
                                  fontSize: 14,
                                )),
                    SizedBox(
                      height: 20,
                    ),
                    Text("Your Information",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                        "Create a free account to see caregivers \nwho meet you needs.",
                        style:
                            Theme.of(context).textTheme.displayLarge!.copyWith(
                                  fontSize: 12,
                                )),
                    SizedBox(
                      height: 40,
                    ),
                    Text(
                      "Full Name",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).disabledColor),
                    ),
                    MyTextField(hintText: "Marian Ramsey", click: () {}),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      "Email",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).disabledColor),
                    ),
                    MyTextField(hintText: "lehieuds@gmail.com", click: () {}),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      "Password",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).disabledColor),
                    ),
                    MyTextField(
                        hintText: " Password",
                        suffixIcon: IconButton(
                          icon: Image.asset(
                            ConstanceData.s1,
                            height: 20,
                          ),
                          onPressed: () {},
                        ),
                        click: () {}),
                    SizedBox(
                      height: 30,
                    ),
                    MyButton(
                        btnName: "Sign Up",
                        click: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SignUpSuccessScreen(),
                            ),
                          );
                        })
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "By signing up, you agree to Caren’s",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12, color: Theme.of(context).disabledColor),
                  ),
                ],
              ),
              SizedBox(
                height: 5,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Term of Service and Privacy Policy",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).primaryColor)),
                ],
              ),
              SizedBox(
                height: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
