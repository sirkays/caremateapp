// ignore_for_file: prefer_const_constructors, sized_box_for_whitespace, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:caremate/Widget/buttons.dart';
import 'package:caremate/Widget/textFiealds2.dart';
import 'package:caremate/home/19_my_favorites_select_language.dart';
import 'package:flutter/material.dart';

class MyFavoritesFilterScreen extends StatefulWidget {
  const MyFavoritesFilterScreen({super.key});

  @override
  State<MyFavoritesFilterScreen> createState() =>
      _MyFavoritesFilterScreenState();
}

class _MyFavoritesFilterScreenState extends State<MyFavoritesFilterScreen> {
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
                  "Filter",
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
                  Text(
                    "General",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  Text(
                    "Type of Care",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 16,
                        ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Container(
                    height: 45,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.isLightTheme
                          ? HexColor("#F0F0F0")
                          : HexColor("#2C2C2E"),
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 45,
                          width: 180,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Center(
                            child: Text(
                              "Babysitter",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Text(
                          "Nanny",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12,
                                  color: Theme.of(context).disabledColor,
                                  fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                          width: 25,
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text(
                    "Available on",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 16,
                        ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "From - To",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12,
                        color: Theme.of(context).disabledColor,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Image.asset(
                        ConstanceData.h42,
                        height: 25,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Text(
                        "Otc 23 - Nov 04 2019",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Gender",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Container(
                    height: 45,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.isLightTheme
                          ? HexColor("#F0F0F0")
                          : HexColor("#2C2C2E"),
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 45,
                          width: 100,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Center(
                            child: Text(
                              "All",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Text(
                          "Male",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12,
                                  color: Theme.of(context).disabledColor,
                                  fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "Female",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12,
                                  color: Theme.of(context).disabledColor,
                                  fontWeight: FontWeight.bold),
                        ),
                        SizedBox(
                          width: 1,
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text(
                    "Location",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12,
                        color: Theme.of(context).disabledColor,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Image.asset(
                        ConstanceData.h37,
                        height: 22,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Text(
                        "Manhattan, NY",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text(
                    "Distance",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.h38
                        : ConstanceData.dh38,
                    fit: BoxFit.fill,
                    width: MediaQuery.of(context).size.width,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Under this anount per hours (\$)",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Image.asset(
                    AppTheme.isLightTheme
                        ? ConstanceData.h39
                        : ConstanceData.dh39,
                    fit: BoxFit.fill,
                    width: MediaQuery.of(context).size.width,
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text(
                    "Experience",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Minimum years experiences",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                        ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Container(
                    height: 45,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.isLightTheme
                          ? HexColor("#F0F0F0")
                          : HexColor("#2C2C2E"),
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 45,
                          width: 80,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Center(
                            child: Text(
                              "Any",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Text(
                          "3+",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).disabledColor,
                              ),
                        ),
                        Text(
                          "5+",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).disabledColor,
                              ),
                        ),
                        Text(
                          "7+",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).disabledColor,
                              ),
                        ),
                        SizedBox(
                          width: 1,
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text(
                    "Able to care for",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 16,
                        ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Infant",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                  fontSize: 14,
                                ),
                          ),
                          SizedBox(
                            height: 5,
                          ),
                          Text(
                            "Age 0-11 month",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 10,
                                    color: Theme.of(context).disabledColor),
                          )
                        ],
                      ),
                      Spacer(),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? Colors.white
                              : HexColor("#3A3A3C"),
                          border: Border.all(
                            color: AppTheme.isLightTheme
                                ? Theme.of(context).primaryColor
                                : HexColor("#3A3A3C"),
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              AppTheme.isLightTheme
                                  ? ConstanceData.h40
                                  : ConstanceData.dh40,
                              height: 20,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      Text(
                        "1",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(
                        width: 20,
                      ),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? Colors.white
                              : HexColor("#3A3A3C"),
                          border: Border.all(
                            color: AppTheme.isLightTheme
                                ? Theme.of(context).primaryColor
                                : HexColor("#3A3A3C"),
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              AppTheme.isLightTheme
                                  ? ConstanceData.h41
                                  : ConstanceData.dh41,
                              height: 20,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  com("Toddler", "Age 1-3 yrs"),
                  SizedBox(
                    height: 30,
                  ),
                  com("Pre-School", "Age 4-5 yrs"),
                  SizedBox(
                    height: 30,
                  ),
                  com("Elementary", "Age 6-10 yrs"),
                  SizedBox(
                    height: 30,
                  ),
                  com("Junior-High", "Age 11+ yrs"),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    children: [
                      Text("Experience with",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 14, fontWeight: FontWeight.bold)),
                      Spacer(),
                      Text("See All",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).primaryColor,
                              )),
                      SizedBox(
                        width: 5,
                      ),
                      Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.h9
                            : ConstanceData.dh9,
                        height: 20,
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Container(
                        height: 45,
                        width: 120,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              ConstanceData.h43,
                              height: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("Diabetes",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    )),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Container(
                        height: 45,
                        width: 150,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              ConstanceData.h43,
                              height: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("Down syndrome",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    )),
                          ],
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text("Qualifications",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Available ASAP"),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Has a car",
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
                      Text("Comfortable with pets",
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
                  com2("Will provide sick care"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("None Smoking"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("College educated"),
                  SizedBox(
                    height: 20,
                  ),
                  com2("Background Check"),
                  SizedBox(
                    height: 30,
                  ),
                  Text("Others",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Text("Language",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 14, fontWeight: FontWeight.bold)),
                      Spacer(),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MyFavoritesSelectLanguageScreen(),
                            ),
                          );
                        },
                        child: Text("See All",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                  fontSize: 12,
                                  color: Theme.of(context).primaryColor,
                                )),
                      ),
                      SizedBox(
                        width: 5,
                      ),
                      Image.asset(
                        AppTheme.isLightTheme
                            ? ConstanceData.h9
                            : ConstanceData.dh9,
                        height: 20,
                      )
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Container(
                        height: 45,
                        width: 110,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              ConstanceData.h43,
                              height: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("English",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    )),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Container(
                        height: 45,
                        width: 110,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.all(Radius.circular(15)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              ConstanceData.h43,
                              height: 20,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("French",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    )),
                          ],
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: MyTextFieald2(
                        hintText: "Enter something…",
                        prefixIcon: IconButton(
                          icon: Image.asset(
                            ConstanceData.s12,
                            height: 20,
                          ),
                          onPressed: () {},
                        ),
                        click: () {}),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Text("Sort by",
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 20,
                  ),
                  Container(
                    height: 45,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.isLightTheme
                          ? HexColor("#F0F0F0")
                          : HexColor("#2C2C2E"),
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 45,
                          width: 120,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          child: Center(
                            child: Text(
                              "Best Match",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        Text(
                          "Closest",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).disabledColor,
                              ),
                        ),
                        Text(
                          "Lowest rate",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                fontSize: 12,
                                color: Theme.of(context).disabledColor,
                              ),
                        ),
                        SizedBox(
                          width: 1,
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                ],
              ),
            ),
            MyButton(
                btnName: "See 69+ Caregivers",
                click: () {
                  Navigator.pop(context);
                })
          ],
        ),
      ),
    );
  }

  Widget com(String tex1, String tex2) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Infant",
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 14,
                  ),
            ),
            SizedBox(
              height: 5,
            ),
            Text(
              "Age 0-11 month",
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 10, color: Theme.of(context).disabledColor),
            )
          ],
        ),
        Spacer(),
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: AppTheme.isLightTheme ? Colors.white : HexColor("#3A3A3C"),
            border: Border.all(
              color: AppTheme.isLightTheme
                  ? Theme.of(context).primaryColor
                  : HexColor("#3A3A3C"),
            ),
            borderRadius: BorderRadius.all(Radius.circular(15)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                AppTheme.isLightTheme ? ConstanceData.h40 : ConstanceData.dh40,
                height: 20,
              ),
            ],
          ),
        ),
        SizedBox(
          width: 20,
        ),
        Text(
          "0",
          style: Theme.of(context)
              .textTheme
              .displayLarge!
              .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(
          width: 20,
        ),
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: AppTheme.isLightTheme ? Colors.white : HexColor("#3A3A3C"),
            border: Border.all(
              color: AppTheme.isLightTheme
                  ? Theme.of(context).primaryColor
                  : HexColor("#3A3A3C"),
            ),
            borderRadius: BorderRadius.all(Radius.circular(15)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                AppTheme.isLightTheme ? ConstanceData.h41 : ConstanceData.dh41,
                height: 20,
              ),
            ],
          ),
        ),
      ],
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
