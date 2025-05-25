// ignore_for_file: prefer_const_constructors, file_names

import 'package:caremate/Constance/constance.dart';
import 'package:caremate/Constance/theme.dart';
import 'package:flutter/material.dart';

class MoreMyPostDetailsScreen extends StatefulWidget {
  const MoreMyPostDetailsScreen({super.key});

  @override
  State<MoreMyPostDetailsScreen> createState() =>
      _MoreMyPostDetailsScreenState();
}

class _MoreMyPostDetailsScreenState extends State<MoreMyPostDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Image.asset(
                ConstanceData.a22,
                fit: BoxFit.fill,
                width: MediaQuery.of(context).size.width,
              ),
              Padding(
                padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: MediaQuery.of(context).padding.top + 20,
                    bottom: MediaQuery.of(context).padding.bottom + 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Image.asset(
                        ConstanceData.a23,
                        height: 40,
                      ),
                    ),
                    Image.asset(
                      ConstanceData.a24,
                      height: 40,
                    )
                  ],
                ),
              )
            ],
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  bottom: MediaQuery.of(context).padding.bottom + 16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Marian Ramsey",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 14, fontWeight: FontWeight.bold)),
                  ],
                ),
                SizedBox(
                  height: 30,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 40,
                      width: 150,
                      decoration: BoxDecoration(
                        color: HexColor("#22B962"),
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Row(
                          children: [
                            Image.asset(
                              ConstanceData.a25,
                              height: 30,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("Trusted Family",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                    )),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Container(
                      height: 40,
                      width: 120,
                      decoration: BoxDecoration(
                        color: HexColor("#73E6FF"),
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Row(
                          children: [
                            Image.asset(
                              ConstanceData.a26,
                              height: 30,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text("CarePro",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                    )),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                Divider(),
                SizedBox(
                  height: 20,
                ),
                Text("Regular afterschool child \ncaregiver needed.",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        )),
                SizedBox(
                  height: 20,
                ),
                Text("1 Children - John - Dogs",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 14,
                        )),
                SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("START",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).disabledColor)),
                        SizedBox(
                          height: 5,
                        ),
                        Text("Tue, Otc 14",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 14, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(
                      width: 100,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("HOURS",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).disabledColor)),
                        SizedBox(
                          height: 5,
                        ),
                        Text("08:00 - 12:00",
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    fontSize: 14, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                Row(
                  children: [
                    Container(
                      height: 35,
                      width: 100,
                      decoration: BoxDecoration(
                        color: HexColor("#73E6FF"),
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Center(
                          child: Text("Regularly",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  )),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Expanded(
                      child: Container(
                        height: 25,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? HexColor("#F0F0F0")
                              : HexColor("#8E8E93"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("S",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).disabledColor,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Expanded(
                      child: Container(
                        height: 25,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? HexColor("#F0F0F0")
                              : HexColor("#8E8E93"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("M",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).disabledColor,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Expanded(
                      child: Container(
                        height: 25,
                        decoration: BoxDecoration(
                          color: HexColor("#0EAD69"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("T",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Expanded(
                      child: Container(
                        height: 25,
                        decoration: BoxDecoration(
                          color: HexColor("#0EAD69"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("W",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Expanded(
                      child: Container(
                        height: 25,
                        decoration: BoxDecoration(
                          color: HexColor("#0EAD69"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("T",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Expanded(
                      child: Container(
                        height: 25,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? HexColor("#F0F0F0")
                              : HexColor("#8E8E93"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("F",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).disabledColor,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 5,
                    ),
                    Expanded(
                      child: Container(
                        height: 25,
                        decoration: BoxDecoration(
                          color: AppTheme.isLightTheme
                              ? HexColor("#F0F0F0")
                              : HexColor("#8E8E93"),
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        child: Center(
                          child: Text("S",
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge!
                                  .copyWith(
                                      fontSize: 12,
                                      color: Theme.of(context).disabledColor,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                Text("Rochester, NY",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 14,
                        )),
                SizedBox(
                  height: 20,
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      AppTheme.isLightTheme
                          ? ConstanceData.a27
                          : ConstanceData.da27,
                      fit: BoxFit.fill,
                      width: MediaQuery.of(context).size.width,
                    ),
                    Image.asset(
                      ConstanceData.a28,
                      height: 70,
                    ),
                  ],
                ),
                SizedBox(
                  height: 30,
                ),
                Text("Description",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                SizedBox(
                  height: 10,
                ),
                Text(
                    "I am looking for a great babysitter for 1 children in Rochester. I would prefer someone who could help out with meal preparation occasionally. I would prefer a babysitter who has their own car and who is comfortable with pets. This would be occasional weekends only with one possible overnight a month.",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 14, color: Theme.of(context).disabledColor)),
                SizedBox(
                  height: 10,
                ),
                Divider(),
                SizedBox(
                  height: 30,
                ),
                Text("Qualifications",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                SizedBox(
                  height: 30,
                ),
                com("Has a car"),
                SizedBox(
                  height: 20,
                ),
                com("Comfortable with pets"),
                SizedBox(
                  height: 20,
                ),
                com("None Smoking"),
                SizedBox(
                  height: 20,
                ),
                com("Background Check"),
                SizedBox(
                  height: 20,
                ),
                Divider(),
                SizedBox(
                  height: 20,
                ),
                Text("Responsibilities",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                SizedBox(
                  height: 20,
                ),
                com("Driving the kids"),
                SizedBox(
                  height: 20,
                ),
                com("Prepares food"),
                SizedBox(
                  height: 20,
                ),
                com("Sleep training"),
                SizedBox(
                  height: 20,
                ),
                com("Potty Training"),
                SizedBox(
                  height: 20,
                ),
                com("Will provide sick care"),
                SizedBox(
                  height: 40,
                ),
                Text("Posted by you on August 6, 2019",
                    style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        fontSize: 12, color: Theme.of(context).disabledColor)),
              ],
            ),
          ),
          Container(
            height: 100,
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
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(15), topRight: Radius.circular(15)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Image.asset(
                    ConstanceData.h23,
                    height: 49,
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("\$15-\$20/hr",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                      SizedBox(
                        height: 5,
                      ),
                      Text("(215 reviews)",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12,
                                  color: Theme.of(context).disabledColor))
                    ],
                  ),
                  Spacer(),
                  Container(
                    height: 45,
                    width: 130,
                    decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.all(Radius.circular(15))),
                    child: Center(
                      child: Text("Edit Post",
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget com(String tex) {
    return Row(
      children: [
        CircleAvatar(
            radius: 3,
            backgroundColor:
                AppTheme.isLightTheme ? Colors.black : Colors.white),
        SizedBox(
          width: 10,
        ),
        Text(tex,
            style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 12,
                )),
      ],
    );
  }
}
