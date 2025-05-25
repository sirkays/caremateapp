// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:flutter/material.dart';

class NotificationEmptyScreen extends StatefulWidget {
  const NotificationEmptyScreen({super.key});

  @override
  State<NotificationEmptyScreen> createState() =>
      _NotificationEmptyScreenState();
}

class _NotificationEmptyScreenState extends State<NotificationEmptyScreen> {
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
                  "Notifications",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  width: 30,
                )
              ],
            ),
            SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Applications",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          color: Theme.of(context).primaryColor,
                        )),
                Text("Interview",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          color: Theme.of(context).disabledColor,
                        )),
                Text("Bookings",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          color: Theme.of(context).disabledColor,
                        ))
              ],
            ),
            SizedBox(
              height: 5,
            ),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: Container(
                    height: 2,
                    width: 40,
                    color: Theme.of(context).primaryColor,
                  ),
                )
              ],
            ),
            Expanded(child: SizedBox()),
            Image.asset(
              ConstanceData.h49,
              height: 150,
            ),
            SizedBox(
              height: 30,
            ),
            Text("No applications yet!",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 15,
            ),
            Text("Your full list of notifications live here.",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      fontSize: 12,
                    )),
            SizedBox(
              height: 100,
            ),
            Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }
}
