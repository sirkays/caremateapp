// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textFiealds.dart';
import 'package:caremate/request/79_payment_completed.dart';
import 'package:flutter/material.dart';

class CreateNewCardScreen extends StatefulWidget {
  const CreateNewCardScreen({super.key});

  @override
  State<CreateNewCardScreen> createState() => _CreateNewCardScreenState();
}

class _CreateNewCardScreenState extends State<CreateNewCardScreen> {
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
                  "Add New Credit Card",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  width: 30,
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
                  Image.asset(
                    ConstanceData.b34,
                    fit: BoxFit.fill,
                    width: MediaQuery.of(context).size.width,
                  ),
                  Text("Card Number",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).disabledColor,
                          )),
                  MyTextField(hintText: "Card Number", click: () {})
                ],
              ),
            ),
            MyButton(
                btnName: "Save",
                click: () {
                  FocusManager.instance.primaryFocus?.unfocus();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentCompletedScreen(),
                    ),
                  );
                })
          ],
        ),
      ),
    );
  }
}




