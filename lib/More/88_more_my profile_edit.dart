// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/textFiealds.dart';
import 'package:flutter/material.dart';

class MoreMyProfileEditScreen extends StatefulWidget {
  const MoreMyProfileEditScreen({super.key});

  @override
  State<MoreMyProfileEditScreen> createState() =>
      _MoreMyProfileEditScreenState();
}

class _MoreMyProfileEditScreenState extends State<MoreMyProfileEditScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: InkWell(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Padding(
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
                    "Profiles",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          ConstanceData.b26,
                          height: 80,
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      "Edit photo",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                            color: Theme.of(context).primaryColor,
                          ),
                    ),
                    SizedBox(
                      height: 40,
                    ),
                    Text(
                      "Full Name",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).disabledColor),
                    ),
                    MyTextField(hintText: "Full Name", click: () {}),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      "Email",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).disabledColor),
                    ),
                    MyTextField(hintText: "Email", click: () {}),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      "Password",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).disabledColor),
                    ),
                    MyTextField(
                        hintText: "Password",
                        suffixIcon: IconButton(
                          icon: Image.asset(
                            ConstanceData.s1,
                            height: 20,
                          ),
                          onPressed: () {},
                        ),
                        click: () {}),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      "Phone Number",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).disabledColor),
                    ),
                    MyTextField(hintText: "Phone Number", click: () {}),
                    SizedBox(
                      height: 20,
                    ),
                    Text(
                      "Home Address",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12, color: Theme.of(context).disabledColor),
                    ),
                    MyTextField(
                        hintText: "Home Address",
                        suffixIcon: IconButton(
                          icon: Image.asset(
                            ConstanceData.b53,
                            height: 20,
                          ),
                          onPressed: () {},
                        ),
                        click: () {}),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
