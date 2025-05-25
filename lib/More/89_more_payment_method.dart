// ignore_for_file: prefer_const_constructors, prefer_typing_uninitialized_variables, avoid_unnecessary_containers, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/More/90_more_payment_method_add_new_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class MorePaymentMethodScreen extends StatefulWidget {
  const MorePaymentMethodScreen({super.key});

  @override
  State<MorePaymentMethodScreen> createState() =>
      _MorePaymentMethodScreenState();
}

class _MorePaymentMethodScreenState extends State<MorePaymentMethodScreen> {
  var doNothing;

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
                  "Payment Method",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const PaymentAd()),
                    );
                  },
                  child: Image.asset(
                    ConstanceData.h41,
                    height: 30,
                  ),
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
                  com(ConstanceData.b35, "Master Card",
                      "xxxx - xxxx - xxxx - 5689"),
                  SizedBox(
                    height: 20,
                  ),
                  com(ConstanceData.b36, "Visa Master",
                      "xxxx - xxxx - xxxx - 6497"),
                  SizedBox(
                    height: 20,
                  ),
                  com(ConstanceData.b35, "Master Card",
                      "xxxx - xxxx - xxxx - 8973"),
                  SizedBox(
                    height: 20,
                  ),
                  com(ConstanceData.b38, "American Express",
                      "xxxx - xxxx - xxxx - 1346"),
                  SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget com(String img2, String tex1, String tex2) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        // dismissible: DismissiblePane(onDismissed: () {}),
        children: [
          SlidableAction(
            // An action can be bigger than the others.
            onPressed: doNothing,
            backgroundColor: HexColor("#FE9870"),
            foregroundColor: Colors.white,
            label: 'Edit',
          ),
          SlidableAction(
            onPressed: doNothing,
            backgroundColor: HexColor("#FA4169"),
            foregroundColor: Colors.white,
            label: 'Save',
          ),
        ],
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppTheme.isLightTheme
                  ? Color.fromARGB(255, 231, 231, 231)
                  : Colors.transparent,
              blurRadius: 6.0,
              spreadRadius: 2.0,
              offset: Offset(0.0, 0.0),
            )
          ],
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.all(Radius.circular(15)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Image.asset(
                img2,
                height: 50,
              ),
              SizedBox(
                width: 10,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tex1,
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    tex2,
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 10,
                        color: Theme.of(context).disabledColor,
                        fontWeight: FontWeight.bold),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
