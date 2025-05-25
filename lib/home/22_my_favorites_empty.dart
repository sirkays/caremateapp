// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:flutter/material.dart';

class MyFavoritesEmptyScreen extends StatefulWidget {
  const MyFavoritesEmptyScreen({super.key});

  @override
  State<MyFavoritesEmptyScreen> createState() => _MyFavoritesEmptyScreenState();
}

class _MyFavoritesEmptyScreenState extends State<MyFavoritesEmptyScreen> {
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
                  "My Favorites",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                Image.asset(
                  AppTheme.isLightTheme
                      ? ConstanceData.h32
                      : ConstanceData.dh32,
                  height: 25,
                ),
              ],
            ),
            Expanded(child: SizedBox()),
            Image.asset(
              ConstanceData.h48,
              height: 150,
            ),
            SizedBox(
              height: 30,
            ),
            Text("You don't save caregivers yet!",
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 12, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 15,
            ),
            Text("Browse the list and save the best caregiver.",
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                      fontSize: 12,
                    )),
            SizedBox(
              height: 30,
            ),
            Container(
              height: 50,
              width: 200,
              decoration: BoxDecoration(
                color: AppTheme.isLightTheme
                    ? Theme.of(context).primaryColor
                    : Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(15)),
              ),
              child: Center(
                child: Text(
                  "Find Caregivers",
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                ),
              ),
            ),
            Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }
}
