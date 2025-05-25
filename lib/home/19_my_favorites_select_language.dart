// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:flutter/material.dart';

class MyFavoritesSelectLanguageScreen extends StatefulWidget {
  const MyFavoritesSelectLanguageScreen({super.key});

  @override
  State<MyFavoritesSelectLanguageScreen> createState() =>
      _MyFavoritesSelectLanguageScreenState();
}

class _MyFavoritesSelectLanguageScreenState
    extends State<MyFavoritesSelectLanguageScreen> {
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
                        ? ConstanceData.h36
                        : ConstanceData.dh36,
                    height: 25,
                  ),
                ),
                Text(
                  "Language",
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
                      .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Clear",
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
                  com2("Afrikaans"),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Albanian",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 14,
                              )),
                      Image.asset(
                        ConstanceData.h45,
                        height: 25,
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Amharic",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 14,
                              )),
                      Image.asset(
                        ConstanceData.h45,
                        height: 25,
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Arabic (Egyptian Spoken)"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Arabic (Levantine)"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Arabic (Modern Standard)"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Arabic (Moroccan Spoken)"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Arabic (Overview)"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Aramaic"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Armenian"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Assamese"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Aymara"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Azerbaijani"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Balochi"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Bamanankan"),
                  SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ),
            MyButton(
                btnName: "OK",
                click: () {
                  Navigator.pop(context);
                })
          ],
        ),
      ),
    );
  }

  Widget com2(String tex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(tex,
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 14,
                )),
        Image.asset(
          ConstanceData.h44,
          height: 25,
        )
      ],
    );
  }
}
