// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/textFiealds2.dart';
import 'package:flutter/material.dart';

class SignUpStep2AddressSerch extends StatefulWidget {
  const SignUpStep2AddressSerch({super.key});

  @override
  State<SignUpStep2AddressSerch> createState() =>
      _SignUpStep2AddressSerchState();
}

class _SignUpStep2AddressSerchState extends State<SignUpStep2AddressSerch> {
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
                  AppTheme.isLightTheme
                      ? ConstanceData.s15
                      : ConstanceData.ds15,
                  height: 25,
                ),
              ),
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
                    height: 25,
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
              SizedBox(
                height: 20,
              ),
              Row(
                children: [
                  Image.asset(
                    ConstanceData.s16,
                    height: 20,
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  Text("00 Nora Mountains Apt. 929",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).primaryColor)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
